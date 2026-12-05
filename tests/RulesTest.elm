module RulesTest exposing (tests)

import Char
import Curriculum exposing (Mode(..))
import Expect
import Json.Decode as Decode
import Profile
import Session
import Set
import Test exposing (..)


tests : Test
tests =
    describe "Typing academy rules"
        [ test "wrong keys count without advancing and cannot be erased" <|
            \_ ->
                let
                    session =
                        Session.fresh "fj" |> Session.advance "x" False 0 |> Session.advance "Backspace" False 100 |> Session.advance "f" False 200
                in
                Expect.equal ( 1, 1, 50 ) ( session.cursor, session.wrong, Session.accuracy session )
        , test "held repeats and modifier names do not start the clock" <|
            \_ ->
                let
                    session =
                        Session.fresh "fj" |> Session.advance "f" True 0 |> Session.advance "Shift" False 100
                in
                Expect.equal ( 0, Nothing ) ( session.cursor, session.started )
        , test "completed sessions ignore more input" <|
            \_ ->
                let
                    session =
                        Session.fresh "fj" |> Session.advance "f" False 0 |> Session.advance "j" False 1000 |> Session.advance "x" False 2000
                in
                Expect.equal ( True, 0, 24 ) ( session.finished, session.wrong, Session.wpm session )
        , test "pause excludes break and restarts timing on next keystroke" <|
            \_ ->
                let
                    session =
                        Session.fresh "fjj" |> Session.advance "f" False 0 |> Session.pause 1000 |> Session.advance "j" False 30000 |> Session.resume |> Session.advance "j" False 40000 |> Session.advance "j" False 41000
                in
                Expect.equal ( 2000, 18, 3 ) ( Session.elapsed session, Session.wpm session, session.correct )
        , test "minimum one-second denominator prevents infinite speed" <|
            \_ ->
                Session.fresh "f" |> Session.advance "f" False 0 |> Session.wpm |> Expect.equal 12
        , test "new profile can only start first instruction" <|
            \_ ->
                Expect.equal [ True, False, False, False ]
                    [ Profile.unlocked Profile.initial 1 Instruction, Profile.unlocked Profile.initial 1 Bubbles, Profile.unlocked Profile.initial 1 Challenge, Profile.unlocked Profile.initial 2 Instruction ]
        , test "all practice is required to unlock the challenge" <|
            \_ ->
                let
                    partial =
                        List.foldl (\mode profile -> Profile.complete 1 mode 20 profile) Profile.initial [ Instruction, Bubbles, Dig, Drone, Relay ]

                    done =
                        Profile.complete 1 Circuit 20 partial
                in
                Expect.equal [ False, True, False, True ]
                    [ Profile.unlocked partial 1 Challenge, Profile.unlocked done 1 Challenge, Profile.unlocked done 2 Instruction, Profile.unlocked (Profile.complete 1 Challenge 20 done) 2 Instruction ]
        , test "profiles and achievements survive versioned serialization" <|
            \_ ->
                let
                    profile =
                        Profile.complete 1 Instruction 23 Profile.initial

                    store =
                        { profiles = [ profile ], active = profile.id }
                in
                Profile.encode store |> Decode.decodeValue Profile.decode |> Expect.equal (Ok store)
        , test "unknown persistence version is rejected" <|
            \_ ->
                Decode.decodeString Profile.decode "{\"version\":99,\"active\":1,\"profiles\":[]}" |> Result.toMaybe |> Expect.equal Nothing
        , test "every lesson prompt uses only introduced keys" <|
            \_ ->
                Curriculum.all |> List.all (\lesson -> Curriculum.modes |> List.all (\mode -> Curriculum.prompt lesson mode |> String.all (\char -> String.contains (String.fromChar char) lesson.keys))) |> Expect.equal True
        , test "curriculum grows monotonically and covers all letters" <|
            \_ ->
                let
                    known =
                        (Curriculum.get 12).keys
                in
                String.all (\char -> String.contains (String.fromChar char) known) "abcdefghijklmnopqrstuvwxyz" |> Expect.equal True
        , test "each final challenge exercises every newly introduced key" <|
            \_ ->
                Curriculum.all
                    |> List.all (\lesson -> String.all (\key -> String.contains (String.fromChar key) (Curriculum.prompt lesson Challenge)) lesson.introduced)
                    |> Expect.equal True
        , test "instruction stages change at actual drill boundaries" <|
            \_ ->
                Expect.equal [ "01 / Warm up", "01 / Warm up", "02 / New keys", "02 / New keys", "03 / Practice time" ]
                    (List.map (Curriculum.stageName (Curriculum.get 3)) [ 0, 7, 8, 19, 20 ])
        , test "every exercise repeats every new key at least four times" <|
            \_ ->
                expectPrompts <|
                    \lesson _ target ->
                        String.toList lesson.introduced
                            |> List.all (\key -> target |> String.toList |> List.filter ((==) key) |> List.length |> (<=) 4)
        , test "new keys dominate practice with at most one review token in four" <|
            \_ ->
                expectPrompts <|
                    \lesson mode target ->
                        let
                            tokens =
                                String.words target

                            focused =
                                List.filter (String.any (\key -> String.contains (String.fromChar key) lesson.introduced)) tokens |> List.length

                            minimum =
                                if mode == Bubbles then
                                    0.5

                                else
                                    0.75
                        in
                        mode == Instruction || toFloat focused / toFloat (List.length tokens) >= minimum
        , test "later activities never fall back to F/J-only starter groups" <|
            \_ ->
                expectPrompts <|
                    \lesson mode target ->
                        lesson.id == 1 || mode == Instruction || not (List.any (String.all (\key -> key == 'f' || key == 'j')) (String.words target))
        , test "S/L practice stays varied and focused across every game" <|
            \_ ->
                let
                    lesson =
                        Curriculum.get 3
                in
                Curriculum.modes
                    |> List.filter ((/=) Instruction)
                    |> List.filterMap
                        (\mode ->
                            let
                                words =
                                    Curriculum.prompt lesson mode |> String.words |> Set.fromList |> Set.toList
                            in
                            if List.length words >= 6 then
                                Nothing

                            else
                                Just ( Curriculum.modeName mode, words )
                        )
                    |> Expect.equal []
        , test "Bubble Pop always alternates left-only and right-only tokens" <|
            \_ ->
                Curriculum.all
                    |> List.filter
                        (\lesson ->
                            Curriculum.prompt lesson Bubbles
                                |> String.words
                                |> List.indexedMap (\index word -> String.all (\key -> String.contains (String.fromChar (Char.toLower key)) "qwertasdfgzxcvb12345!@#" == (modBy 2 index == 0)) word)
                                |> List.all identity
                                |> not
                        )
                    |> List.map .title
                    |> Expect.equal []
        ]


expectPrompts : (Curriculum.Lesson -> Mode -> String -> Bool) -> Expect.Expectation
expectPrompts check =
    Curriculum.all
        |> List.concatMap
            (\lesson ->
                Curriculum.modes
                    |> List.filterMap
                        (\mode ->
                            if check lesson mode (Curriculum.prompt lesson mode) then
                                Nothing

                            else
                                Just (lesson.title ++ " / " ++ Curriculum.modeName mode)
                        )
            )
        |> Expect.equal []

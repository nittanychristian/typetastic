module Curriculum exposing (Lesson, Mode(..), all, availableWords, finger, get, modeId, modeName, modes, prompt, stageName)

import Char


type alias Lesson =
    { id : Int, title : String, keys : String, introduced : String, briefing : String }


type Mode
    = Instruction
    | Bubbles
    | Dig
    | Drone
    | Relay
    | Circuit
    | Challenge


modes : List Mode
modes =
    [ Instruction, Bubbles, Dig, Drone, Relay, Circuit, Challenge ]


modeId : Mode -> Int
modeId mode =
    case mode of
        Instruction ->
            0

        Bubbles ->
            1

        Dig ->
            2

        Drone ->
            3

        Relay ->
            4

        Circuit ->
            5

        Challenge ->
            6


modeName : Mode -> String
modeName mode =
    case mode of
        Instruction ->
            "Meet the keys"

        Bubbles ->
            "Bubble Pop"

        Dig ->
            "Treasure Dig"

        Drone ->
            "Happy Delivery"

        Relay ->
            "Happy Mail"

        Circuit ->
            "Rainbow Lights"

        Challenge ->
            "Star Challenge"


all : List Lesson
all =
    let
        definitions =
            [ ( "Meet F and J", "fj", "Feel the bumps on F and J. Left pointer on F. Right pointer on J. Use a thumb for space." )
            , ( "Home row heroes", "dk", "Keep your pointers on F and J. Left middle finger on D. Right middle finger on K." )
            , ( "Find your rhythm", "sl", "Your ring fingers press S on the left and L on the right. Return to home row after every reach." )
            , ( "Pinky power", "a;", "Use your left pinky for A and your right pinky for semicolon. Keep your wrists relaxed." )
            , ( "Meet G and H", "gh", "Reach inward with your index fingers: left to G, right to H. Return to F and J." )
            , ( "Reach for the sky", "ei", "Reach up with your middle fingers: left to E, right to I. Keep looking at the screen." )
            , ( "Ready, reach!", "ru", "Your index fingers reach up: left to R and right to U." )
            , ( "Top row team", "ty", "Reach toward the center of the top row: left index to T, right index to Y." )
            , ( "Wonderful W and O", "wo", "Use the ring fingers for W and O, then return to S and L." )
            , ( "Pinky party", "qp", "Your pinkies reach up to Q and P. A gentle reach is all you need." )
            , ( "Down we go", "zxcv", "Left pinky to Z, ring to X, middle to C, index to V. Return to home row." )
            , ( "Alphabet superstars", "bnm", "Left index reaches B; right index reaches N and M. You now know every letter." )
            , ( "Big letter bash", "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "Hold the opposite hand's Shift key for capitals. Release it after the letter." )
            , ( "Number parade", "0123456789", "Reach up to the number row. Left hand handles 1–5; right hand handles 6–0." )
            , ( "Punctuation party", ",.'?!", "Use right middle finger for comma, ring for period and pinky for apostrophe. Shift makes ? and !." )
            , ( "Symbol safari", ":/-()@#", "Combine Shift and number keys for symbols. Accuracy comes first, then speed." )
            ]

        accumulate ( title, introduced, briefing ) ( known, lessons ) =
            let
                keys =
                    known ++ introduced

                lesson =
                    Lesson (List.length lessons + 1) title keys introduced briefing
            in
            ( keys, lessons ++ [ lesson ] )
    in
    definitions |> List.foldl accumulate ( " ", [] ) |> Tuple.second


get : Int -> Lesson
get id =
    all |> List.filter (\lesson -> lesson.id == id) |> List.head |> Maybe.withDefault (Lesson 1 "Meet F and J" " fj" "fj" "Start on F and J.")


availableWords : Lesson -> List String
availableWords lesson =
    String.words "a as at an am dad add ask sad lad lads salad lass fall all hall had glad glass half has dash ash gag gas hag sass glad jade lake safe sail deal sea feel field feed see seed leaf lid like life hide side slide sled red fire ride rule fur rug use us rush hush sure dish fish free deer tree true try tray day dry sky task stay take tall hay shy they week wood world look owl low row we owe wool oil loop pool pop puppy quiet quest quick quiz queen quack park paper keep zip wax cave vex voice zebra brave brown moon sun map jump name calm fly cat dog bug bed box cup van vet cab jam nap man mom milk bun banana noon Pip Sunny Happy Hello Robot Rainbow Stars Type Learn 0 1 2 3 4 5 6 7 8 9 10 42 99 2026 go. ready! yes? hi, it's 1/2 (go) @home #1 end:"
        |> List.filter (String.all (\key -> String.contains (String.fromChar key) lesson.keys))


type alias PracticePool =
    { focus : List Char
    , known : List Char
    , words : List String
    }


isLeft : Char -> Bool
isLeft key =
    String.contains (String.fromChar (Char.toLower key)) "qwertasdfgzxcvb12345!@#"


poolFor : Lesson -> (Char -> Bool) -> PracticePool
poolFor lesson allowed =
    { focus = String.toList lesson.introduced |> List.filter allowed
    , known = String.toList lesson.keys |> List.filter (\key -> key /= ' ' && allowed key)
    , words = availableWords lesson |> List.filter (String.all allowed)
    }


itemAt : Int -> List a -> Maybe a
itemAt index items =
    List.drop (modBy (max 1 (List.length items)) index) items |> List.head


containsFocus : PracticePool -> String -> Bool
containsFocus pool word =
    String.any (\key -> List.member key pool.focus) word


olderKeys : PracticePool -> List Char
olderKeys pool =
    pool.known |> List.filter (\key -> not (List.member key pool.focus))


withoutStarters : List Char -> List Char
withoutStarters keys =
    List.filter (\key -> key /= 'f' && key /= 'j') keys


anchorFor : PracticePool -> Char -> Int -> Char
anchorFor pool key variation =
    let
        sameHand =
            olderKeys pool |> List.filter (\known -> isLeft known == isLeft key)

        recent =
            case withoutStarters sameHand of
                [] ->
                    sameHand

                others ->
                    others

        lowercase =
            List.filter Char.isLower recent

        candidates =
            if List.isEmpty lowercase then
                recent

            else
                lowercase
    in
    candidates |> List.reverse |> itemAt variation |> Maybe.withDefault key


coverageGroup : PracticePool -> Int -> Char -> String
coverageGroup pool index key =
    let
        next =
            itemAt (index + 1) pool.focus |> Maybe.withDefault key
    in
    String.fromList [ key, anchorFor pool key index, key, next, key ]


coverage : PracticePool -> List String
coverage pool =
    List.indexedMap (coverageGroup pool) pool.focus


focusDrill : PracticePool -> Char -> Int -> String
focusDrill pool key variation =
    let
        anchor =
            anchorFor pool key variation

        neighbor =
            itemAt variation pool.focus |> Maybe.withDefault key
    in
    String.fromList
        (case modBy 4 variation of
            0 ->
                [ key, anchor, key ]

            1 ->
                [ anchor, key, key ]

            2 ->
                [ key, key, anchor ]

            _ ->
                [ key, neighbor, key ]
        )


reviewWord : PracticePool -> Int -> String
reviewWord pool index =
    let
        words =
            List.filter (not << containsFocus pool) pool.words

        old =
            olderKeys pool

        reviewKeys =
            withoutStarters old |> List.reverse
    in
    case itemAt index words of
        Just word ->
            word

        Nothing ->
            if List.isEmpty reviewKeys && not (List.isEmpty pool.focus) then
                pool.focus |> itemAt index |> Maybe.map (\key -> focusDrill pool key index) |> Maybe.withDefault ""

            else
                let
                    keys =
                        if List.isEmpty reviewKeys then
                            old

                        else
                            reviewKeys
                in
                List.range index (index + 2) |> List.filterMap (\position -> itemAt position keys) |> String.fromList


focusWord : PracticePool -> Int -> String
focusWord pool index =
    case itemAt index pool.focus of
        Nothing ->
            reviewWord pool index

        Just key ->
            let
                variation =
                    index // max 1 (List.length pool.focus)

                words =
                    List.filter (String.contains (String.fromChar key)) pool.words
            in
            itemAt variation words |> Maybe.withDefault (focusDrill pool key variation)


practice : PracticePool -> Int -> Int -> List String
practice pool offset count =
    List.range 0 (count - 1)
        |> List.map
            (\index ->
                if modBy 4 index == 3 then
                    reviewWord pool (offset + index // 4)

                else
                    focusWord pool (offset + index - index // 4)
            )


instructionStages : Lesson -> List ( String, String )
instructionStages lesson =
    let
        pool =
            poolFor lesson (always True)

        previous =
            get (max 1 (lesson.id - 1))

        warmupKeys =
            String.toList previous.keys |> List.filter (\key -> String.contains (String.fromChar key) "asdfghjkl;")

        warmup =
            warmupKeys |> List.map String.fromChar |> String.join " "
    in
    [ ( "01 / Warm up", warmup )
    , ( "02 / New keys", coverage pool |> String.join " " )
    , ( "03 / Practice time", practice pool 0 12 |> String.join " " )
    ]


prompt : Lesson -> Mode -> String
prompt lesson mode =
    let
        pool =
            poolFor lesson (always True)

        normal offset count =
            coverage pool ++ practice pool offset count |> String.join " "

        left =
            poolFor lesson isLeft

        right =
            poolFor lesson (not << isLeft)

        handWord hand index =
            List.drop index (coverage hand) |> List.head |> Maybe.withDefault (focusWord hand index)

        rounds =
            max 6 (max (List.length left.focus) (List.length right.focus))
    in
    case mode of
        Instruction ->
            instructionStages lesson |> List.map Tuple.second |> String.join " "

        Bubbles ->
            List.range 0 (rounds - 1) |> List.concatMap (\index -> [ handWord left index, handWord right index ]) |> String.join " "

        Dig ->
            normal 0 12

        Drone ->
            normal 3 16

        Relay ->
            normal 6 16

        Circuit ->
            normal 9 12

        Challenge ->
            normal 12 20


stageName : Lesson -> Int -> String
stageName lesson cursor =
    let
        current remaining stages =
            case stages of
                ( name, content ) :: rest ->
                    if remaining <= String.length content then
                        name

                    else
                        current (remaining - String.length content - 1) rest

                [] ->
                    "03 / Word practice"
    in
    current cursor (instructionStages lesson)


finger : Char -> String
finger char =
    let
        key =
            Char.toLower char

        belongs chars =
            String.contains (String.fromChar key) chars

        base =
            if key == ' ' then
                "Either thumb · Space"

            else if belongs "qaz1!" then
                "Left pinky"

            else if belongs "wsx2@" then
                "Left ring finger"

            else if belongs "edc3#" then
                "Left middle finger"

            else if belongs "rfvtgb45$%" then
                "Left pointer finger"

            else if belongs "yhnujm67^&" then
                "Right pointer finger"

            else if belongs "ik,8*" then
                "Right middle finger"

            else if belongs "ol.9(" then
                "Right ring finger"

            else
                "Right pinky"
    in
    if Char.isUpper char || String.contains (String.fromChar char) "!?@#:()" then
        base ++ " + opposite Shift"

    else
        base

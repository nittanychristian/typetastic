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
    let
        bank =
            String.words "fj jf ff jj fff jjj fjf jfj dad add ask sad lad lads flask fall hall had glad glass half has dash ash jade lake safe sail deal sea feel field feed red fire ride rule fur rug true try tray tree day dry sky task stay take week wood world look owl quiet quest park paper keep quick zip wax cave vex voice zebra brave brown moon sun map jump name calm fly Pip Sunny Happy Hello Robot Rainbow Stars Type Learn 10 42 99 2026 go. ready! yes? hi, it's 1/2 (go) @home #1 end:"

        legal word =
            String.all (\c -> String.contains (String.fromChar c) lesson.keys) word

        words =
            List.filter legal bank
    in
    if List.isEmpty words then
        [ "fj", "jf" ]

    else
        words


cycleWords : List String -> Int -> Int -> String
cycleWords words offset count =
    List.range offset (offset + count - 1)
        |> List.map (\index -> List.drop (modBy (max 1 (List.length words)) index) words |> List.head |> Maybe.withDefault "fj")
        |> String.join " "


newKeys : Lesson -> String
newKeys lesson =
    lesson.introduced |> String.toList |> List.map String.fromChar |> String.join " "


instructionStages : Lesson -> List ( String, String )
instructionStages lesson =
    let
        words =
            availableWords lesson

        warmup =
            (get (max 1 (lesson.id - 1))).keys
                |> String.toList
                |> List.filter (\key -> String.contains (String.fromChar key) "asdfghjkl;")
                |> List.map String.fromChar
                |> String.join " "
    in
    [ ( "01 / Warm up", warmup ++ " " ++ warmup )
    , ( "02 / New keys", newKeys lesson ++ " " ++ newKeys lesson )
    , ( "03 / Word practice", cycleWords words (max 0 (List.length words - 10)) 10 )
    ]


prompt : Lesson -> Mode -> String
prompt lesson mode =
    let
        words =
            availableWords lesson

        practice offset count =
            cycleWords words (max 0 (List.length words - offset)) count

        handWords hand fallback =
            words
                |> List.filter (String.all (\key -> String.contains (String.fromChar (Char.toLower key)) hand))
                |> List.reverse
                |> List.take 6
                |> (\found ->
                        if List.isEmpty found then
                            [ fallback ]

                        else
                            found
                   )

        left =
            handWords "qwertasdfgzxcvb12345!@#" "f"

        right =
            handWords "yuiophjklnm67890;:',./?()" "j"

        bubbles =
            List.range 0 5 |> List.concatMap (\index -> [ cycleWords left index 1, cycleWords right index 1 ]) |> String.join " "
    in
    case mode of
        Instruction ->
            instructionStages lesson |> List.map Tuple.second |> String.join " "

        Bubbles ->
            bubbles

        Dig ->
            newKeys lesson ++ " " ++ practice 10 12

        Drone ->
            newKeys lesson ++ " " ++ practice 16 16

        Relay ->
            newKeys lesson ++ " " ++ practice 14 14

        Circuit ->
            newKeys lesson ++ " " ++ practice 8 12

        Challenge ->
            newKeys lesson ++ " " ++ cycleWords words 0 6 ++ " " ++ practice 12 12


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

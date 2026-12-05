port module Main exposing (main)

import Browser
import Char
import Curriculum exposing (Lesson, Mode(..))
import Dict
import Html exposing (Html, button, div, footer, h1, h2, h3, header, input, label, main_, nav, option, p, section, select, small, span, strong, text)
import Html.Attributes exposing (..)
import Html.Events exposing (onClick, onInput)
import Json.Decode as D
import Json.Encode as E
import Profile exposing (Profile, Store)
import Session exposing (Session)


port save : E.Value -> Cmd msg


port tone : String -> Cmd msg


port storageStatus : (Bool -> msg) -> Sub msg


port interrupted : (() -> msg) -> Sub msg


port keystroke : (E.Value -> msg) -> Sub msg


port clock : (Float -> msg) -> Sub msg


type Screen
    = Hub
    | Playing
    | Results
    | Settings


type alias Model =
    { store : Store, lesson : Int, mode : Mode, session : Session, screen : Screen, storageOk : Bool, profileName : String, notice : String }


type Msg
    = ChooseLesson Int
    | Start Mode
    | Key E.Value
    | Tick Float
    | Pause
    | Resume
    | GoHub
    | OpenSettings
    | SetSpeed String
    | SetAccuracy String
    | ToggleSound
    | Name String
    | AddProfile
    | SwitchProfile String
    | Storage Bool


main : Program E.Value Model Msg
main =
    Browser.element { init = init, update = update, view = view, subscriptions = subscriptions }


init : E.Value -> ( Model, Cmd Msg )
init flags =
    let
        restored =
            D.decodeValue (D.field "saved" Profile.decode) flags

        store =
            Result.withDefault (Store [ Profile.initial ] 1) restored

        storageOk =
            D.decodeValue (D.field "storageAvailable" D.bool) flags |> Result.withDefault False

        existingSave =
            D.decodeValue (D.field "saved" (D.nullable D.value)) flags |> Result.withDefault Nothing

        notice =
            if existingSave /= Nothing && Result.toMaybe restored == Nothing then
                "This save could not be read. A fresh local session is ready."

            else
                ""
    in
    ( Model store (nextLesson (active store)) Instruction (Session.fresh "") Hub storageOk "" notice, Cmd.none )


active : Store -> Profile
active store =
    store.profiles |> List.filter (\profile -> profile.id == store.active) |> List.head |> Maybe.withDefault Profile.initial


nextLesson : Profile -> Int
nextLesson profile =
    Curriculum.all |> List.filter (\lesson -> not (Profile.isComplete profile lesson.id Challenge)) |> List.head |> Maybe.map .id |> Maybe.withDefault 16


persist : Model -> ( Model, Cmd Msg )
persist model =
    ( model, save (Profile.encode model.store) )


changeProfile : (Profile -> Profile) -> Model -> Model
changeProfile change model =
    let
        store =
            model.store
    in
    { model
        | store =
            { store
                | profiles =
                    List.map
                        (\profile ->
                            if profile.id == store.active then
                                change profile

                            else
                                profile
                        )
                        store.profiles
            }
    }


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        profile =
            active model.store
    in
    case msg of
        ChooseLesson id ->
            if Profile.unlocked profile id Instruction then
                ( { model | lesson = id }, Cmd.none )

            else
                ( model, Cmd.none )

        Start mode ->
            if Profile.unlocked profile model.lesson mode then
                ( { model | mode = mode, screen = Playing, session = Session.fresh (Curriculum.prompt (Curriculum.get model.lesson) mode) }, Cmd.none )

            else
                ( model, Cmd.none )

        Key value ->
            case D.decodeValue (D.map3 (\key repeated time -> ( key, repeated, time )) (D.field "key" D.string) (D.field "repeat" D.bool) (D.field "time" D.float)) value of
                Ok ( key, repeated, time ) ->
                    if model.screen /= Playing then
                        ( model, Cmd.none )

                    else if key == "Escape" then
                        update Pause model

                    else
                        let
                            session =
                                Session.advance key repeated time model.session

                            feedback =
                                if profile.sound && session.correct /= model.session.correct then
                                    tone "correct"

                                else if profile.sound && session.wrong /= model.session.wrong then
                                    tone "wrong"

                                else
                                    Cmd.none

                            passed =
                                model.mode /= Challenge || (Session.wpm session >= profile.goalWpm && Session.accuracy session >= profile.goalAccuracy)

                            finished =
                                { model
                                    | session = session
                                    , screen =
                                        if session.finished then
                                            Results

                                        else
                                            Playing
                                }

                            result =
                                if session.finished && passed then
                                    changeProfile (Profile.complete model.lesson model.mode (Session.wpm session)) finished

                                else
                                    finished
                        in
                        ( result
                        , Cmd.batch
                            [ feedback
                            , if session.finished then
                                save (Profile.encode result.store)

                              else
                                Cmd.none
                            ]
                        )

                Err _ ->
                    ( model, Cmd.none )

        Tick time ->
            let
                session =
                    model.session
            in
            if model.screen == Playing && not session.paused && session.started /= Nothing then
                ( { model | session = { session | lastTime = Basics.max session.lastTime time } }, Cmd.none )

            else
                ( model, Cmd.none )

        Pause ->
            if model.screen == Playing then
                ( { model | session = Session.pause model.session.lastTime model.session }, Cmd.none )

            else
                ( model, Cmd.none )

        Resume ->
            ( { model | session = Session.resume model.session }, Cmd.none )

        GoHub ->
            ( { model | screen = Hub }, Cmd.none )

        OpenSettings ->
            ( { model | screen = Settings }, Cmd.none )

        SetSpeed value ->
            persist (changeProfile (\current -> { current | goalWpm = clamp 1 120 (String.toInt value |> Maybe.withDefault current.goalWpm) }) model)

        SetAccuracy value ->
            persist (changeProfile (\current -> { current | goalAccuracy = clamp 50 100 (String.toInt value |> Maybe.withDefault current.goalAccuracy) }) model)

        ToggleSound ->
            persist (changeProfile (\current -> { current | sound = not current.sound }) model)

        Name value ->
            ( { model | profileName = value }, Cmd.none )

        AddProfile ->
            if String.isEmpty (String.trim model.profileName) then
                ( model, Cmd.none )

            else
                let
                    id =
                        (List.map .id model.store.profiles |> List.maximum |> Maybe.withDefault 0) + 1

                    newProfile =
                        { initialProfile | id = id, name = String.left 24 (String.trim model.profileName) }
                in
                persist { model | store = Store (model.store.profiles ++ [ newProfile ]) id, profileName = "", lesson = 1, screen = Hub }

        SwitchProfile raw ->
            let
                id =
                    String.toInt raw |> Maybe.withDefault profile.id

                store =
                    model.store

                selected =
                    { store | active = id }
            in
            if List.any (\current -> current.id == id) store.profiles then
                persist { model | store = selected, lesson = nextLesson (active selected), screen = Hub }

            else
                ( model, Cmd.none )

        Storage ok ->
            ( { model | storageOk = ok }, Cmd.none )


initialProfile : Profile
initialProfile =
    Profile.initial


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch [ keystroke Key, clock Tick, storageStatus Storage, interrupted (\_ -> Pause) ]


view : Model -> Html Msg
view model =
    let
        profile =
            active model.store
    in
    div [ class "app" ]
        [ header [ class "topbar" ]
            [ button [ class "brand", onClick GoHub, attribute "aria-label" "Typetastic home" ] [ span [ class "brand-mark", attribute "aria-hidden" "true" ] [ span [] [], span [] [] ], span [] [ text "type", strong [] [ text "tastic" ], small [] [ text "a little practice. a lot of fun!" ] ] ]
            , nav [] [ button [ classList [ ( "nav-active", model.screen == Hub ) ], onClick GoHub ] [ text "Play" ], button [ onClick OpenSettings ] [ text "Settings" ] ]
            , div [ class "profile-chip" ] [ span [ class "avatar" ] [ text (String.left 1 profile.name) ], span [] [ small [] [ text "HELLO, TYPING FRIEND!" ], strong [] [ text profile.name ] ] ]
            ]
        , case model.screen of
            Hub ->
                hub model profile

            Playing ->
                play model profile

            Results ->
                results model profile

            Settings ->
                settings model profile
        , footer []
            [ span []
                [ span [ classList [ ( "status-dot", True ), ( "warning", not model.storageOk ) ] ] []
                , text
                    (if model.storageOk then
                        "Your progress is saved here."

                     else
                        "Storage unavailable · progress lasts for this session"
                    )
                ]
            , span [] [ text "Made for little fingers and big imaginations." ]
            ]
        , if String.isEmpty model.notice then
            text ""

          else
            p [ class "notice", attribute "role" "status" ] [ text model.notice ]
        ]


mascot : String -> Html Msg
mascot extraClass =
    Html.img [ src "assets/pip.png", alt "Pip, your friendly typing robot", class ("pip-image " ++ extraClass), attribute "width" "400", attribute "height" "400" ] []


nextActivity : Model -> Profile -> Mode
nextActivity model profile =
    Curriculum.modes |> List.filter (\mode -> Profile.unlocked profile model.lesson mode && not (Profile.isComplete profile model.lesson mode)) |> List.head |> Maybe.withDefault Instruction


hub : Model -> Profile -> Html Msg
hub model profile =
    let
        lesson =
            Curriculum.get model.lesson

        completed =
            List.filter (Profile.isComplete profile lesson.id) Curriculum.modes |> List.length

        mastered =
            List.filter (\item -> Profile.isComplete profile item.id Challenge) Curriculum.all |> List.length

        next =
            nextActivity model profile
    in
    main_ [ class "dashboard" ]
        [ section [ class "mission-content" ]
            [ section [ class "welcome" ]
                [ div [ class "welcome-copy" ]
                    [ div [ class "eyebrow" ] [ span [] [ text "✦" ], text "READY, SET, TYPE!" ]
                    , h1 [] [ text "Small fingers.", Html.br [] [], span [] [ text "Big adventures!" ] ]
                    , p [] [ text "Hi! I’m Pip. Let’s learn new keys and play together." ]
                    , div [ class "hero-chips" ] [ span [] [ text "⌨ Learn" ], span [] [ text "✦ Play" ], span [] [ text "★ Grow" ] ]
                    ]
                , div [ class "hero-art" ] [ span [ class "hero-speech" ] [ text "You’ve got this!" ], mascot "hero-pip", span [ class "hero-star star-one" ] [ text "★" ], span [ class "hero-star star-two" ] [ text "✦" ], span [ class "hero-star star-three" ] [ text "✧" ] ]
                ]
            , section [ class "mission-banner" ]
                [ div [ class "mission-number" ] [ text (String.fromInt lesson.id) ]
                , div [ class "mission-description" ] [ small [] [ text ("LEVEL " ++ String.fromInt lesson.id) ], h2 [] [ text lesson.title ], p [] [ text ("Up next: " ++ Curriculum.modeName next) ] ]
                , div [ class "new-keys" ] [ small [] [ text "YOUR NEW KEYS" ], div [] (lesson.introduced |> String.toList |> List.take 6 |> List.map (\key -> span [ class "mini-key" ] [ text (String.fromChar key) ])) ]
                , button [ class "primary big-play", onClick (Start next), attribute "data-next-play" "true" ] [ text "Let’s play!", span [] [ text "➜" ] ]
                ]
            , div [ class "section-label" ] [ div [] [ h2 [] [ text "Choose a game" ], p [] [ text "Learn your keys, then try each game!" ] ], span [ class "progress-pill" ] [ text ("★ " ++ String.fromInt completed ++ " / 7 finished") ] ]
            , div [ class "activities" ] (List.map (activityCard profile lesson) Curriculum.modes)
            , section [ class "level-trail" ]
                [ div [ class "trail-heading" ] [ div [] [ h2 [] [ text "Your adventure path" ], p [] [ text "One little step. One big hooray!" ] ], span [ class "progress-pill" ] [ text ("★ " ++ String.fromInt mastered ++ " / 16 levels") ] ]
                , div [ class "lesson-list" ] (List.map (lessonButton model profile) Curriculum.all)
                ]
            , div [ class "bottom-panels" ]
                [ div [ class "tip-panel" ] [ mascot "tip-pip", div [] [ h3 [] [ text "Pip’s typing tip" ], p [] [ text lesson.briefing ] ] ]
                , div [ class "goals-panel" ] [ h3 [] [ text "Little goals. Big smiles." ], div [ class "goals" ] [ stat (String.fromInt profile.goalWpm) "words a minute", stat (String.fromInt profile.goalAccuracy ++ "%") "correct keys" ], button [ class "text-button", onClick OpenSettings ] [ text "Grown-ups: change goals →" ] ]
                ]
            , if mastered == 16 then
                p [ class "completion" ] [ text "You did it! All 16 levels! Pick a favorite and play again." ]

              else
                text ""
            ]
        ]


pad : Int -> String
pad number =
    String.padLeft 2 '0' (String.fromInt number)


lessonButton : Model -> Profile -> Lesson -> Html Msg
lessonButton model profile lesson =
    let
        open =
            Profile.unlocked profile lesson.id Instruction

        done =
            Profile.isComplete profile lesson.id Challenge
    in
    button
        [ classList [ ( "lesson-button", True ), ( "selected", lesson.id == model.lesson ), ( "level-done", done ) ]
        , disabled (not open)
        , onClick (ChooseLesson lesson.id)
        , title lesson.title
        , attribute "aria-label"
            (pad lesson.id
                ++ " "
                ++ lesson.title
                ++ (if done then
                        " completed"

                    else if open then
                        ""

                    else
                        " locked"
                   )
            )
        , attribute "aria-pressed"
            (if lesson.id == model.lesson then
                "true"

             else
                "false"
            )
        ]
        [ span [ class "lesson-number" ]
            [ text
                (if done then
                    "★"

                 else
                    String.fromInt lesson.id
                )
            ]
        , span [ class "level-name" ]
            [ text
                (if done then
                    "Hooray!"

                 else if open then
                    "Let’s go!"

                 else
                    "Soon"
                )
            ]
        ]


activityDescription : Mode -> String
activityDescription mode =
    case mode of
        Instruction ->
            "Find the keys with Pip!"

        Bubbles ->
            "Pop, pop! Catch the bubbles."

        Dig ->
            "Find a sparkly surprise!"

        Drone ->
            "Fly a special delivery."

        Relay ->
            "Send a note to a friend."

        Circuit ->
            "Light up a rainbow!"

        Challenge ->
            "Ready? Show your new skills!"


activityIllustration : Mode -> Html Msg
activityIllustration mode =
    let
        piece name =
            span [ class name ] []

        art =
            case mode of
                Instruction ->
                    [ div [ class "toy-keyboard" ] (List.map (\key -> span [] [ text key ]) [ "a", "s", "d", "f", "j", "k", "l", "★" ]), piece "art-spark spark-a", piece "art-spark spark-b" ]

                Bubbles ->
                    List.range 1 5
                        |> List.map
                            (\index ->
                                span [ class ("toy-bubble bubble-" ++ String.fromInt index) ]
                                    [ text
                                        (if modBy 2 index == 0 then
                                            "j"

                                         else
                                            "f"
                                        )
                                    ]
                            )

                Dig ->
                    [ piece "dirt-hill", piece "toy-crystal crystal-one", piece "toy-crystal crystal-two", piece "toy-crystal crystal-three", piece "art-spark spark-a", piece "art-spark spark-b" ]

                Drone ->
                    [ piece "toy-cloud cloud-one", piece "toy-cloud cloud-two", div [ class "toy-drone" ] [ piece "propeller propeller-left", piece "propeller propeller-right", piece "drone-eye eye-left", piece "drone-eye eye-right", piece "drone-parcel" ], piece "toy-hill" ]

                Relay ->
                    [ div [ class "toy-mailbox" ] [ piece "mailbox-face", piece "mailbox-flag" ], div [ class "toy-envelope" ] [ text "♥" ], piece "toy-cloud cloud-one" ]

                Circuit ->
                    [ div [ class "toy-rainbow" ] [ piece "rainbow-band", piece "rainbow-inner" ], piece "toy-cloud cloud-one", piece "toy-cloud cloud-two", piece "art-spark spark-a" ]

                Challenge ->
                    [ div [ class "toy-trophy" ] [ span [] [ text "★" ] ], piece "art-spark spark-a", piece "art-spark spark-b", piece "trophy-confetti" ]
    in
    div [ class ("activity-art art-" ++ String.fromInt (Curriculum.modeId mode)), attribute "aria-hidden" "true" ] art


activityCard : Profile -> Lesson -> Mode -> Html Msg
activityCard profile lesson mode =
    let
        open =
            Profile.unlocked profile lesson.id mode

        done =
            Profile.isComplete profile lesson.id mode
    in
    button [ classList [ ( "activity-card", True ), ( "activity-" ++ String.fromInt (Curriculum.modeId mode), True ), ( "completed", done ), ( "wide-card", mode == Challenge ) ], onClick (Start mode), disabled (not open), attribute "data-mode" (String.fromInt (Curriculum.modeId mode)) ]
        [ activityIllustration mode
        , div [ class "activity-copy" ]
            [ small []
                [ text
                    (if mode == Instruction then
                        "START HERE"

                     else if mode == Challenge then
                        "THE BIG FINISH"

                     else
                        "GAME " ++ String.fromInt (Curriculum.modeId mode)
                    )
                ]
            , h3 [] [ text (Curriculum.modeName mode) ]
            , p [] [ text (activityDescription mode) ]
            ]
        , span [ class "card-status" ]
            [ text
                (if done then
                    "✓ Play again"

                 else if open then
                    "Play!  ➜"

                 else if mode == Challenge then
                    "Finish the games first"

                 else
                    "Learn your keys first"
                )
            ]
        ]


stat : String -> String -> Html Msg
stat number caption =
    div [ class "stat" ] [ strong [] [ text number ], small [] [ text caption ] ]


meter : Float -> Html Msg
meter amount =
    div [ class "meter", attribute "role" "progressbar", attribute "aria-valuenow" (String.fromInt (round (amount * 100))), attribute "aria-valuemin" "0", attribute "aria-valuemax" "100", attribute "aria-label" "Progress" ] [ div [ style "width" (String.fromFloat (amount * 100) ++ "%") ] [] ]


play : Model -> Profile -> Html Msg
play model profile =
    let
        session =
            model.session

        lesson =
            Curriculum.get model.lesson

        expected =
            Session.expected session |> Maybe.withDefault ' '
    in
    main_
        [ class "training"
        , attribute "data-typing"
            (if session.paused then
                "paused"

             else
                "active"
            )
        ]
        [ div [ class "training-header" ] [ div [] [ small [] [ text ("LEVEL " ++ String.fromInt lesson.id ++ " · " ++ lesson.title) ], h1 [] [ text (Curriculum.modeName model.mode) ] ], button [ class "secondary", onClick Pause ] [ text "Ⅱ Pause" ] ]
        , div [ class "session-stats" ] [ stat (String.fromInt (Session.wpm session)) "words a minute", stat (String.fromInt (Session.accuracy session) ++ "%") "correct keys", stat (String.fromInt (round (Session.progress session * 100)) ++ "%") "all done", stat (String.fromInt profile.goalWpm ++ " / " ++ String.fromInt profile.goalAccuracy ++ "%") "your goals" ]
        , scene model
        , section [ classList [ ( "typing-panel", True ), ( "mistake", session.mistake ) ] ]
            [ div [ class "typing-heading" ]
                [ small []
                    [ text
                        (if model.mode == Instruction then
                            Curriculum.stageName lesson session.cursor

                         else
                            "Type the glowing letter"
                        )
                    ]
                , span [ attribute "role" "status" ]
                    [ text
                        (if session.mistake then
                            "Oops! Try the glowing key."

                         else if session.started == Nothing then
                            "Ready? Start typing!"

                         else
                            "You’re doing great!"
                        )
                    ]
                ]
            , div [ class "prompt", attribute "aria-label" "Typing prompt", attribute "data-target" session.target ]
                (session.target
                    |> String.toList
                    |> List.indexedMap
                        (\index char ->
                            span [ classList [ ( "typed", index < session.cursor ), ( "current", index == session.cursor ), ( "wrong", index == session.cursor && session.mistake ) ] ]
                                [ text
                                    (if char == ' ' then
                                        "·"

                                     else
                                        String.fromChar char
                                    )
                                ]
                        )
                )
            , meter (Session.progress session)
            , p [ class "typing-help" ] [ text "Dots mean space. Made a mistake? Just try that key again!" ]
            ]
        , if model.mode == Challenge then
            p [ class "challenge-hint" ] [ text "No glowing keys this time. You can do it!" ]

          else
            div [ class "keyboard-panel" ]
                [ p [ class "finger-hint" ]
                    [ strong []
                        [ text
                            (if expected == ' ' then
                                "SPACE"

                             else
                                String.fromChar expected
                            )
                        ]
                    , text ("  ·  " ++ Curriculum.finger expected)
                    ]
                , keyboard expected
                , if model.mode == Instruction then
                    p [ class "briefing" ] [ text lesson.briefing ]

                  else
                    text ""
                ]
        , if session.paused then
            div [ class "modal-backdrop" ] [ section [ class "pause-modal", attribute "role" "dialog", attribute "aria-modal" "true", attribute "aria-label" "Game paused" ] [ mascot "pause-pip", h2 [] [ text "Time for a wiggle!" ], p [] [ text "Stretch your fingers. Pip will wait for you." ], button [ class "primary", onClick Resume, autofocus True ] [ text "Keep playing →" ], button [ class "text-button", onClick GoHub ] [ text "Back to games" ] ] ]

          else
            text ""
        ]


scene : Model -> Html Msg
scene model =
    let
        amount =
            Session.progress model.session

        percent =
            String.fromFloat (amount * 80) ++ "%"

        next =
            Session.expected model.session
                |> Maybe.map
                    (\key ->
                        if key == ' ' then
                            "space"

                        else
                            String.fromChar key
                    )
                |> Maybe.withDefault "★"

        caption =
            case model.mode of
                Instruction ->
                    "Find the glowing key. Pip is cheering for you!"

                Bubbles ->
                    "Type the letters and pop the bubbles!"

                Dig ->
                    "Keep typing to find your shiny treasure!"

                Drone ->
                    "Help your flying friend bring the present home!"

                Relay ->
                    "Type a happy note. Send a little smile!"

                Circuit ->
                    "Every key adds a little more rainbow!"

                Challenge ->
                    "One last game. Let’s see what you can do!"

        visual =
            case model.mode of
                Instruction ->
                    div [ class "lesson-scene" ] [ mascot "scene-pip", span [ class "scene-key" ] [ text next ], span [ class "scene-cheer" ] [ text "Let’s type!" ] ]

                Bubbles ->
                    div [ class "bubble-scene" ]
                        (List.range 0 5
                            |> List.map
                                (\index ->
                                    span [ classList [ ( "signal-bubble", True ), ( "caught", toFloat (index + 1) / 6 <= amount ) ], style "--i" (String.fromInt index) ]
                                        [ text
                                            (if toFloat (index + 1) / 6 <= amount then
                                                "★"

                                             else if index == Basics.min 5 (floor (amount * 6)) then
                                                next

                                             else if modBy 2 index == 0 then
                                                "f"

                                             else
                                                "j"
                                            )
                                        ]
                                )
                        )

                Dig ->
                    div [ class "dig-scene" ] [ activityIllustration Dig, div [ class "rock-cover", style "width" (String.fromFloat ((1 - amount) * 100) ++ "%") ] [], span [ class "treasure-counter" ] [ text (String.fromInt (round (amount * 100)) ++ "% found!") ] ]

                Drone ->
                    div [ class "drone-scene" ] [ span [ class "toy-cloud cloud-one" ] [], span [ class "toy-cloud cloud-two" ] [], span [ class "route-line" ] [], div [ class "flying-friend", style "left" percent ] [ activityIllustration Drone ], span [ class "outpost" ] [ text "⌂" ] ]

                Relay ->
                    div [ class "relay-scene" ] [ activityIllustration Relay, div [ class "letter-progress" ] [ span [] [ text "A note for a friend" ], meter amount, strong [] [ text (String.fromInt (round (amount * 100)) ++ "% sent!") ] ] ]

                Circuit ->
                    div [ class "circuit-scene" ] [ activityIllustration Circuit, div [ class "circuit-lights" ] (List.range 1 8 |> List.map (\index -> span [ classList [ ( "circuit-node", True ), ( "lit", toFloat index / 8 <= amount ) ] ] [ text "★" ])) ]

                Challenge ->
                    div [ class "challenge-scene" ] [ activityIllustration Challenge, span [ class "scene-cheer" ] [ text "Go, super typist!" ] ]
    in
    section [ class ("game-scene scene-" ++ String.fromInt (Curriculum.modeId model.mode)) ] [ visual, p [] [ text caption ] ]


keyboard : Char -> Html Msg
keyboard expected =
    let
        shifted =
            Char.isUpper expected || String.contains (String.fromChar expected) "!?@#:()"

        base =
            case expected of
                '!' ->
                    '1'

                '@' ->
                    '2'

                '#' ->
                    '3'

                '(' ->
                    '9'

                ')' ->
                    '0'

                '?' ->
                    '/'

                ':' ->
                    ';'

                _ ->
                    Char.toLower expected

        row chars =
            div [ class "keyboard-row" ] (chars |> String.toList |> List.map (\key -> span [ classList [ ( "keycap", True ), ( "next-key", key == base ), ( "home-key", key == 'f' || key == 'j' ) ] ] [ text (String.fromChar key) ]))
    in
    div [ class "keyboard", attribute "aria-label" "Keyboard finger guide" ]
        [ row "1234567890-=", row "qwertyuiop", row "asdfghjkl;'", div [ class "keyboard-row" ] [ span [ classList [ ( "keycap shift-key", True ), ( "next-key", shifted && String.contains (String.fromChar base) "yuiophjklnm7890,.;'/" ) ] ] [ text "shift" ], row "zxcvbnm,./", span [ classList [ ( "keycap shift-key", True ), ( "next-key", shifted && not (String.contains (String.fromChar base) "yuiophjklnm7890,.;'/") ) ] ] [ text "shift" ] ], div [ class "keyboard-row" ] [ span [ classList [ ( "keycap space-key", True ), ( "next-key", expected == ' ' ) ] ] [ text "space" ] ] ]


results : Model -> Profile -> Html Msg
results model profile =
    let
        session =
            model.session

        passed =
            model.mode /= Challenge || (Session.wpm session >= profile.goalWpm && Session.accuracy session >= profile.goalAccuracy)

        errors =
            Dict.toList session.errors |> List.sortBy (\( _, count ) -> -count) |> List.take 5

        next =
            nextActivity model profile
    in
    main_ [ class "results-page" ]
        [ section [ classList [ ( "result-card", True ), ( "celebrating", passed ) ] ]
            [ div [ class "celebration-stars", attribute "aria-hidden" "true" ] [ span [] [ text "★" ], span [] [ text "★" ], span [] [ text "★" ] ]
            , mascot "result-pip"
            , h1 []
                [ text
                    (if passed then
                        if model.mode == Challenge then
                            "You’re a typing star!"

                        else
                            "Woo-hoo! You did it!"

                     else
                        "You’re getting stronger!"
                    )
                ]
            , p []
                [ text
                    (if passed then
                        if model.mode == Challenge then
                            if model.lesson == 16 then
                                "All 16 levels! That’s super-duper typing!"

                            else
                                "Hooray! A new level is ready for you."

                        else
                            "Pip is doing a happy dance. Let’s play another game!"

                     else
                        "A little more practice, a little more sparkle. Let’s try again!"
                    )
                ]
            , div [ class "session-stats" ] [ stat (String.fromInt (Session.wpm session)) "words a minute", stat (String.fromInt (Session.accuracy session) ++ "%") "correct keys", stat (String.fromInt session.wrong) "keys to practice", stat (String.fromInt (Basics.max 1 (round (Session.elapsed session / 1000))) ++ "s") "typing time" ]
            , if model.mode == Challenge then
                p [ class "goal-summary" ] [ text ("Your goals: " ++ String.fromInt profile.goalWpm ++ " words a minute · " ++ String.fromInt profile.goalAccuracy ++ "% correct keys") ]

              else
                text ""
            , if List.isEmpty errors then
                p [ class "perfect" ] [ text "Every key was right. High five!" ]

              else
                div [ class "weak-keys" ]
                    [ small [] [ text "Let’s practice these keys" ]
                    , div []
                        (List.map
                            (\( key, _ ) ->
                                span [ class "weak-key" ]
                                    [ text
                                        (if key == " " then
                                            "space"

                                         else
                                            key
                                        )
                                    ]
                            )
                            errors
                        )
                    ]
            , div [ class "result-actions" ]
                [ if passed && model.mode /= Challenge then
                    button [ class "primary", onClick (Start next), attribute "data-next-play" "true" ] [ text "Next game! →" ]

                  else if not passed then
                    button [ class "primary", onClick (Start model.mode) ] [ text "Try again! →" ]

                  else
                    text ""
                , button [ class "secondary", onClick GoHub ] [ text "Back to games" ]
                , if passed then
                    button [ class "text-button", onClick (Start model.mode) ] [ text "Play this one again" ]

                  else
                    text ""
                ]
            ]
        ]


settings : Model -> Profile -> Html Msg
settings model profile =
    main_ [ class "settings-page" ]
        [ div [ class "eyebrow" ] [ text "A LITTLE HELP FROM A GROWN-UP" ]
        , h1 [] [ text "Settings" ]
        , p [] [ text "Make practice just right for your child. Start with accurate keys, then build speed." ]
        , div [ class "settings-grid" ]
            [ section [ class "settings-card" ]
                [ h2 [] [ text "Practice goals" ]
                , label [] [ text "Speed goal (words per minute)", input [ type_ "number", Html.Attributes.min "1", Html.Attributes.max "120", value (String.fromInt profile.goalWpm), onInput SetSpeed, attribute "data-setting" "speed" ] [] ]
                , label [] [ text "Correct keys goal (%)", input [ type_ "number", Html.Attributes.min "50", Html.Attributes.max "100", value (String.fromInt profile.goalAccuracy), onInput SetAccuracy, attribute "data-setting" "accuracy" ] [] ]
                , p [] [ text "The Star Challenge checks both goals. Finished levels stay finished when you change goals." ]
                , button
                    [ class "secondary"
                    , onClick ToggleSound
                    , attribute "aria-pressed"
                        (if profile.sound then
                            "true"

                         else
                            "false"
                        )
                    ]
                    [ text
                        (if profile.sound then
                            "Typing sounds: on"

                         else
                            "Typing sounds: off"
                        )
                    ]
                ]
            , section [ class "settings-card" ]
                [ h2 [] [ text "Who’s playing?" ]
                , p [] [ text "Each player gets their own adventure on this browser." ]
                , label [] [ text "Choose a player", select [ onInput SwitchProfile, value (String.fromInt profile.id), attribute "data-setting" "profile" ] (List.map (\current -> option [ value (String.fromInt current.id), selected (current.id == profile.id) ] [ text current.name ]) model.store.profiles) ]
                , label [] [ text "New player’s name", input [ type_ "text", maxlength 24, placeholder "e.g. Sunny", value model.profileName, onInput Name, attribute "data-setting" "name" ] [] ]
                , button [ class "primary", disabled (String.isEmpty (String.trim model.profileName)), onClick AddProfile ] [ text "Add player →" ]
                , small [] [ text "Progress is saved on this browser and device. Clearing site data removes it." ]
                ]
            ]
        , button [ class "text-button", onClick GoHub ] [ text "← Back to games" ]
        ]

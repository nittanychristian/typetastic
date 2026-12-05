module Session exposing (Session, accuracy, advance, elapsed, expected, fresh, pause, progress, resume, wpm)

import Dict exposing (Dict)


type alias Session =
    { target : String
    , cursor : Int
    , correct : Int
    , wrong : Int
    , errors : Dict String Int
    , accumulated : Float
    , started : Maybe Float
    , lastTime : Float
    , paused : Bool
    , finished : Bool
    , mistake : Bool
    }


fresh : String -> Session
fresh target =
    Session target 0 0 0 Dict.empty 0 Nothing 0 False False False


expected : Session -> Maybe Char
expected session =
    session.target
        |> String.dropLeft session.cursor
        |> String.uncons
        |> Maybe.map Tuple.first


elapsed : Session -> Float
elapsed session =
    session.accumulated + (session.started |> Maybe.map (\start -> max 0 (session.lastTime - start)) |> Maybe.withDefault 0)


accuracy : Session -> Int
accuracy session =
    if session.correct + session.wrong == 0 then
        100

    else
        round (100 * toFloat session.correct / toFloat (session.correct + session.wrong))


wpm : Session -> Int
wpm session =
    if session.correct == 0 then
        0

    else
        round (toFloat session.correct * 12000 / max 1000 (elapsed session))


progress : Session -> Float
progress session =
    toFloat session.cursor / toFloat (max 1 (String.length session.target))


advance : String -> Bool -> Float -> Session -> Session
advance key repeated time session =
    if session.paused || session.finished || repeated || String.length key /= 1 then
        session

    else
        let
            timed =
                { session | started = Just (Maybe.withDefault time session.started), lastTime = max time session.lastTime }
        in
        if Just key == Maybe.map String.fromChar (expected session) then
            let
                moved =
                    { timed | cursor = timed.cursor + 1, correct = timed.correct + 1, mistake = False }
            in
            if moved.cursor >= String.length moved.target then
                { moved | accumulated = elapsed moved, started = Nothing, finished = True }

            else
                moved

        else
            let
                wanted =
                    expected session |> Maybe.map String.fromChar |> Maybe.withDefault ""
            in
            { timed | wrong = timed.wrong + 1, mistake = True, errors = Dict.update wanted (\count -> Just (Maybe.withDefault 0 count + 1)) timed.errors }


pause : Float -> Session -> Session
pause time session =
    let
        timed =
            { session | lastTime = max time session.lastTime }
    in
    { timed | accumulated = elapsed timed, started = Nothing, paused = True }


resume : Session -> Session
resume session =
    { session | paused = False, started = Nothing }

module Profile exposing (Profile, Store, complete, decode, encode, initial, isComplete, unlocked)

import Curriculum exposing (Mode(..), modeId)
import Json.Decode as D
import Json.Encode as E
import Set exposing (Set)


type alias Profile =
    { id : Int, name : String, goalWpm : Int, goalAccuracy : Int, sound : Bool, completed : Set String, bestWpm : Int }


type alias Store =
    { profiles : List Profile, active : Int }


initial : Profile
initial =
    Profile 1 "Nova" 8 85 False Set.empty 0


key : Int -> Mode -> String
key lesson mode =
    String.fromInt lesson ++ ":" ++ String.fromInt (modeId mode)


isComplete : Profile -> Int -> Mode -> Bool
isComplete profile lesson mode =
    Set.member (key lesson mode) profile.completed


complete : Int -> Mode -> Int -> Profile -> Profile
complete lesson mode speed profile =
    { profile | completed = Set.insert (key lesson mode) profile.completed, bestWpm = max speed profile.bestWpm }


unlocked : Profile -> Int -> Mode -> Bool
unlocked profile lesson mode =
    let
        lessonOpen =
            lesson == 1 || isComplete profile (lesson - 1) Challenge
    in
    lessonOpen
        && (case mode of
                Instruction ->
                    True

                Challenge ->
                    List.all (isComplete profile lesson) [ Instruction, Bubbles, Dig, Drone, Relay, Circuit ]

                _ ->
                    isComplete profile lesson Instruction
           )


encode : Store -> E.Value
encode store =
    E.object [ ( "version", E.int 1 ), ( "active", E.int store.active ), ( "profiles", E.list encodeProfile store.profiles ) ]


encodeProfile : Profile -> E.Value
encodeProfile profile =
    E.object
        [ ( "id", E.int profile.id )
        , ( "name", E.string profile.name )
        , ( "goalWpm", E.int profile.goalWpm )
        , ( "goalAccuracy", E.int profile.goalAccuracy )
        , ( "sound", E.bool profile.sound )
        , ( "completed", E.list E.string (Set.toList profile.completed) )
        , ( "bestWpm", E.int profile.bestWpm )
        ]


decode : D.Decoder Store
decode =
    D.field "version" D.int
        |> D.andThen
            (\version ->
                if version /= 1 then
                    D.fail "Unknown save version"

                else
                    D.map2 Store (D.field "profiles" (D.list decodeProfile)) (D.field "active" D.int)
                        |> D.andThen
                            (\store ->
                                if List.isEmpty store.profiles || not (List.any (\profile -> profile.id == store.active) store.profiles) then
                                    D.fail "Invalid profile selection"

                                else
                                    D.succeed store
                            )
            )


decodeProfile : D.Decoder Profile
decodeProfile =
    D.map7 Profile
        (D.field "id" D.int)
        (D.field "name" D.string)
        (D.field "goalWpm" D.int |> D.map (clamp 1 120))
        (D.field "goalAccuracy" D.int |> D.map (clamp 50 100))
        (D.field "sound" D.bool)
        (D.field "completed" (D.list D.string) |> D.map Set.fromList)
        (D.field "bestWpm" D.int |> D.map (max 0))

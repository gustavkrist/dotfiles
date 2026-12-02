open Fake.Core

open Shared

[<EntryPoint>]
let main argv =
    let initialInput =
        match argv with
        | [| s |] -> s
        | _ -> ""

    let pipe = StreamRef.Empty

    CreateProcess.fromRawCommand "chezmoi" [ "managed"; "--path-style"; "absolute"; "--exclude"; "dirs" ]
    |> CreateProcess.withStandardOutput (CreatePipe pipe)
    |> Proc.start
    |> ignore

    let fileArgs =
        CreateProcess.fromRawCommand
            "fzf"
            [
                "-q"
                initialInput
                "-m"
                "--height"
                "90%"
                "--preview"
                "bat --theme Nord --style=numbers --color=always --line-range :500 '{}'"
                "--preview-window"
                "~4,+{2}+4/3,<80(down)"
            ]
        |> CreateProcess.withStandardInput (UseStream(true, pipe.Value))
        |> CreateProcess.redirectOutput
        |> Proc.run
        |> fun out -> out.Result.Output.Trim().Split "\n" |> Array.filter ((<>) "") |> Array.toList

    if fileArgs.IsEmpty |> not then
        CreateProcess.fromRawCommand "chezmoi" ([ "edit"; "--apply"; "--watch" ] @ fileArgs)
        |> Proc.run
        |> Cli.getExitCode
    else
        0

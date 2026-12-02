#nowarn 25
open System.Text.RegularExpressions

open Fake.Core

open Shared

let fzfArgs initialInput cmPath cmAbbrev =
    let reloadCmd =
        $"reload:rg --column --color=always --smart-case {{q}} {cmPath} | sed 's:{cmPath}:{cmAbbrev}:g; s:/private_dot_config/:/.config/:g'|| :"

    [
        "-q"
        initialInput
        "--height"
        "90%"
        "--disabled"
        "--ansi"
        "--bind"
        $"start:{reloadCmd}"
        "--bind"
        $"change:{reloadCmd}"
        "--delimiter"
        ":"
        "--accept-nth"
        "{1}|{2}"
        "--freeze-right"
        "1"
        "--hscroll-off"
        "50"
        "--preview"
        $"""bat --style=full --color=always --highlight-line {{2}} $(echo {{1}} | sed "s:{cmAbbrev}:{cmPath}:; s:/.config/:/private_dot_config/:")"""
        "--preview-window"
        "~4,+{2}+4/3,<80(down)"
    ]

[<EntryPoint>]
let main argv =
    let initialInput =
        match argv with
        | [| s |] -> s
        | _ -> ""

    let cmPath = Cli.runBuffered "chezmoi" [ "source-path" ]

    let cmAbbrev =
        Regex.Matches(cmPath, @"/\.?\w")
        |> Seq.map (fun m -> m.Value)
        |> String.concat ""

    let fzfRes = Cli.runBuffered "fzf" (fzfArgs initialInput cmPath cmAbbrev)

    if String.isNotNullOrEmpty fzfRes then
        let [| file; line |] = fzfRes.Split "|"

        let file =
            file.Replace(cmAbbrev, cmPath).Replace("/.config/", "/private_dot_config/")

        let file = Cli.runBuffered "chezmoi" [ "target-path"; file ]

        CreateProcess.fromRawCommand "chezmoi" [ "edit"; "--apply"; "--watch"; file ]
        |> CreateProcess.setEnvironmentVariable "EDITOR" $"nvim +{line}"
        |> Proc.run
        |> Cli.getExitCode
    else
        0

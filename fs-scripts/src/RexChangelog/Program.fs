open System.Globalization

open Fake.Core
open FSharp.Data

open Shared

let BASE_URL = "https://blob.superlogical.com/public/changelog/"
let dkCulture = CultureInfo("da-DK")

type Changelogs =
    JsonProvider<
        """{"schemaVersion": 1, "updatedAt": "2026-11-23T23:02:55.005Z", "releases": [{"platform": "windows", "version": "0.1.1-preview.36", "build": 438, "title": "Rex v0.1.1-preview.36 (Windows)", "releasedAt": "2026-11-23T23:02:53.578Z", "path": "windows/0.1.1-preview.36.json"}]}"""
     >

type Log =
    JsonProvider<
        """{"schemaVersion": 1, "platform": "mac", "version": "0.1.0-preview.33", "build": 2061, "title": "Rex v0.1.0-preview.33 (Mac)", "releasedAt": "2026-11-19T18:32:46.721Z", "previousVersion": "0.1.0-preview.32", "commit": "1a480a41a003ce9c3488c647cae2c747abaf5d23", "baseCommit": "3baad338739d6fce384fb877cd4c9c358b714254", "includes": [{"platform": "server", "version": "0.1.0-preview.21", "commit": "202b1b3fc0219883112258a8d0f9f95e2d47daa9" }], "markdown": "markdown string"}""",
        Encoding="UTF-8"
     >

let changelog = Changelogs.Load(BASE_URL + "index.json")

let logString numLogs =
    async {
        let! changelog = Changelogs.AsyncLoad(BASE_URL + "index.json")

        return!
            Array.take numLogs changelog.Releases
            |> Array.map (fun r -> Log.AsyncLoad(BASE_URL + r.Path))
            |> Array.map (
                Async.map (fun l ->
                    $"## {l.Platform} - {l.Version} - {l.ReleasedAt.ToLocalTime().ToString(dkCulture)}\n\n{l.Markdown}")
            )
            |> Async.Parallel
            |> Async.map (String.concat "\n---\n")
    }

[<EntryPoint>]
let main argv =
    let numLogs =
        match argv with
        | [| n |] -> int n
        | _ -> 10

    let logText = logString numLogs |> Async.RunSynchronously

    let pipe = StreamRef.Empty

    CreateProcess.fromRawCommand "rich" [ "-m"; "--force-terminal"; "-" ]
    |> CreateProcess.withInputString logText
    |> CreateProcess.withStandardOutput (CreatePipe pipe)
    |> Proc.start
    |> ignore

    CreateProcess.fromRawCommand "less" [ "-R" ]
    |> CreateProcess.withStandardInput (UseStream(true, pipe.Value))
    |> Proc.run
    |> Cli.getExitCode

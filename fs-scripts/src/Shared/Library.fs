namespace Shared

open Fake.Core

module Cli =
    let runBuffered cmd args =
        CreateProcess.fromRawCommand cmd args
        |> CreateProcess.redirectOutput
        |> Proc.run
        |> fun out -> out.Result.Output.Trim()

    let getExitCode (res: ProcessResult<_>) = res.ExitCode

    let getOutput (res: ProcessResult<ProcessOutput>) = res.Result.Output


module CreateProcess =
    let withInputString (string: string) =
        CreateProcess.withStandardInput (UseStream(true, new System.IO.StringStream(string, System.Text.Encoding.UTF8)))

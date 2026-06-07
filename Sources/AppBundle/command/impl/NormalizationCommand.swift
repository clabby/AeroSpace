import Common

struct NormalizationCommand: Command {
    let args: NormalizationCmdArgs
    /*conforms*/ let shouldResetClosedWindowsCache: Bool = true

    @MainActor
    func run(_ env: CmdEnv, _ io: CmdIo) -> BinaryExitCode {
        guard let target = args.resolveTargetOrReportError(env, io) else { return .fail }
        let workspace = target.workspace
        workspace.normalizationMode = args.mode.val
        workspace.normalizeContainers()
        return .succ
    }
}

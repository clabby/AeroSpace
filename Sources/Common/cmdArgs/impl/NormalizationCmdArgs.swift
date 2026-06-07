public struct NormalizationCmdArgs: CmdArgs {
    /*conforms*/ public var commonState: CmdArgsCommonState
    public var mode: Lateinit<NormalizationMode> = .uninitialized

    public init(rawArgs: StrArrSlice) { self.commonState = .init(rawArgs) }
    public static let parser: CmdParser<Self> = .init(
        kind: .normalization,
        allowInConfig: true,
        help: normalization_help_generated,
        flags: [
            "--workspace": workspaceSubArgParser(),
        ],
        posArgs: [newMandatoryPosArgParser(\.mode, parseNormalizationMode, placeholder: NormalizationMode.unionLiteral)],
    )

    public init(rawArgs: [String], mode: NormalizationMode) {
        self.commonState = .init(rawArgs.slice)
        self.mode = .initialized(mode)
    }
}

public enum NormalizationMode: String, CaseIterable, Sendable {
    case bsp
    case none
}

private func parseNormalizationMode(input: PosArgParserInput) -> ParsedCliArgs<NormalizationMode> {
    .init(parseEnum(input.arg, NormalizationMode.self), advanceBy: 1)
}

import Common

func parseWorkspaceToNormalization(_ raw: Json, _ backtrace: ConfigBacktrace, _ errors: inout [ConfigParseError]) -> [String: NormalizationMode] {
    guard let rawTable = raw.asDictOrNil else {
        errors += [expectedActualTypeError(expected: .table, actual: raw.tomlType, backtrace)]
        return [:]
    }

    var result: [String: NormalizationMode] = [:]
    for (workspaceName, rawMode) in rawTable {
        if let mode = parseNormalizationMode(rawMode, backtrace + .key(workspaceName)).getOrNil(appendErrorTo: &errors) {
            result[workspaceName] = mode
        }
    }
    return result
}

private func parseNormalizationMode(_ raw: Json, _ backtrace: ConfigBacktrace) -> ParsedConfig<NormalizationMode> {
    parseString(raw, backtrace).flatMap { rawMode in
        NormalizationMode(rawValue: rawMode)
            .orFailure(.semantic(backtrace, "Can't parse normalization '\(rawMode)'. Possible values: (bsp|none)"))
    }
}

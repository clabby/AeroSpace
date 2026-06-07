@testable import AppBundle
import Common
import XCTest

@MainActor
final class NormalizationCommandTest: XCTestCase {
    override func setUp() async throws { setUpWorkspacesForTests() }

    func testBspNormalizesTilingWindowsIntoBinaryTree() async throws {
        let workspace = Workspace.get(byName: name)
        assertEquals(workspace.focusWorkspace(), true)
        workspace.rootTilingContainer.apply {
            TestWindow.new(id: 1, parent: $0)
            TestWindow.new(id: 2, parent: $0)
            TestWindow.new(id: 3, parent: $0)
            TestWindow.new(id: 4, parent: $0)
            TestWindow.new(id: 5, parent: $0)
        }

        try await NormalizationCommand(args: NormalizationCmdArgs(rawArgs: [], mode: .bsp)).run(.defaultEnv, .emptyStdin)

        assertEquals(
            workspace.rootTilingContainer.layoutDescription,
            .h_tiles([
                .window(1),
                .v_tiles([
                    .window(2),
                    .h_tiles([
                        .window(3),
                        .v_tiles([.window(4), .window(5)]),
                    ]),
                ]),
            ]),
        )
    }

    func testBspCanBePersistentForWorkspace() async throws {
        let workspace = Workspace.get(byName: name)
        assertEquals(workspace.focusWorkspace(), true)
        workspace.rootTilingContainer.apply {
            TestWindow.new(id: 1, parent: $0)
            TestWindow.new(id: 2, parent: $0)
        }

        try await NormalizationCommand(args: NormalizationCmdArgs(rawArgs: [], mode: .bsp)).run(.defaultEnv, .emptyStdin)
        TestWindow.new(id: 3, parent: workspace.rootTilingContainer)
        refreshModel()

        assertEquals(
            workspace.rootTilingContainer.layoutDescription,
            .h_tiles([
                .window(1),
                .v_tiles([.window(2), .window(3)]),
            ]),
        )
    }

    func testBspCanBeDisabledForWorkspace() async throws {
        let workspace = Workspace.get(byName: name)
        assertEquals(workspace.focusWorkspace(), true)

        try await NormalizationCommand(args: NormalizationCmdArgs(rawArgs: [], mode: .bsp)).run(.defaultEnv, .emptyStdin)
        try await NormalizationCommand(args: NormalizationCmdArgs(rawArgs: [], mode: .none)).run(.defaultEnv, .emptyStdin)
        TestWindow.new(id: 1, parent: workspace.rootTilingContainer)
        TestWindow.new(id: 2, parent: workspace.rootTilingContainer)
        TestWindow.new(id: 3, parent: workspace.rootTilingContainer)
        refreshModel()

        assertEquals(workspace.rootTilingContainer.layoutDescription, .h_tiles([.window(1), .window(2), .window(3)]))
    }

    func testConfigCanSetDefaultBspForWorkspace() {
        let workspace = Workspace.get(byName: name)
        config.workspaceToNormalization = [name: .bsp]
        workspace.rootTilingContainer.apply {
            TestWindow.new(id: 1, parent: $0)
            TestWindow.new(id: 2, parent: $0)
            TestWindow.new(id: 3, parent: $0)
        }

        refreshModel()

        assertEquals(
            workspace.rootTilingContainer.layoutDescription,
            .h_tiles([
                .window(1),
                .v_tiles([.window(2), .window(3)]),
            ]),
        )
    }

    func testCommandCanOverrideConfiguredDefaultBsp() async throws {
        let workspace = Workspace.get(byName: name)
        assertEquals(workspace.focusWorkspace(), true)
        config.workspaceToNormalization = [name: .bsp]

        try await NormalizationCommand(args: NormalizationCmdArgs(rawArgs: [], mode: .none)).run(.defaultEnv, .emptyStdin)
        workspace.rootTilingContainer.apply {
            TestWindow.new(id: 1, parent: $0)
            TestWindow.new(id: 2, parent: $0)
            TestWindow.new(id: 3, parent: $0)
        }
        refreshModel()

        assertEquals(workspace.rootTilingContainer.layoutDescription, .h_tiles([.window(1), .window(2), .window(3)]))
    }
}

import Common

extension Workspace {
    @MainActor func normalizeContainers() {
        rootTilingContainer.unbindEmptyAndAutoFlatten() // Beware! rootTilingContainer may change after this line of code
        if config.enableNormalizationOppositeOrientationForNestedContainers {
            rootTilingContainer.normalizeOppositeOrientationForNestedContainers()
        }
        switch normalizationMode {
            case .none: break
            case .bsp: normalizeBsp()
        }
    }

    @MainActor private func normalizeBsp() {
        let root = rootTilingContainer
        let windows = root.allLeafWindowsRecursive
        let mostRecentWindow = root.mostRecentWindowRecursive

        for window in windows {
            window.unbindFromParent()
        }
        for child in root.children {
            child.unbindFromParent()
        }

        root.bindBsp(windows, orientation: root.orientation)
        mostRecentWindow?.markAsMostRecentChild()
    }
}

extension TilingContainer {
    @MainActor fileprivate func unbindEmptyAndAutoFlatten() {
        if let child = children.singleOrNil(), config.enableNormalizationFlattenContainers && (child is TilingContainer || !isRootContainer) {
            child.unbindFromParent()
            let mru = parent?.mostRecentChild
            let previousBinding = unbindFromParent()
            child.bind(to: previousBinding.parent, adaptiveWeight: previousBinding.adaptiveWeight, index: previousBinding.index)
            (child as? TilingContainer)?.unbindEmptyAndAutoFlatten()
            if mru != self {
                mru?.markAsMostRecentChild()
            } else {
                child.markAsMostRecentChild()
            }
        } else {
            for child in children {
                (child as? TilingContainer)?.unbindEmptyAndAutoFlatten()
            }
            if children.isEmpty && !isRootContainer {
                unbindFromParent()
            }
        }
    }
}

extension TilingContainer {
    @MainActor fileprivate func bindBsp(_ windows: [Window], orientation: Orientation) {
        if windows.isEmpty {
            return
        }
        if windows.count == 1 {
            windows[0].bind(to: self, adaptiveWeight: 1, index: INDEX_BIND_LAST)
            return
        }

        let split = windows.count / 2
        bindBspBranch(Array(windows[..<split]), orientation: orientation.opposite)
        bindBspBranch(Array(windows[split...]), orientation: orientation.opposite)
    }

    @MainActor private func bindBspBranch(_ windows: [Window], orientation: Orientation) {
        if windows.count == 1 {
            windows[0].bind(to: self, adaptiveWeight: 1, index: INDEX_BIND_LAST)
            return
        }

        let container = TilingContainer(parent: self, adaptiveWeight: 1, orientation, .tiles, index: INDEX_BIND_LAST)
        container.bindBsp(windows, orientation: orientation)
    }
}

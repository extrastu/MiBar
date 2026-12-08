import AppKit
import SwiftUI

/// 菜单底部操作栏组件（设置、刷新状态、关于、退出）
struct LightMenuFooterView: View {
    @Bindable var store: LightStore
    @Binding var isShowingAbout: Bool

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .opacity(0.25)
                .padding(.bottom, 7)

            MenuItemRow(
                title: "设置",
                icon: "gearshape",
                shortcutHint: "⌘,",
                hasChevron: true
            ) {
                store.isEditingConfiguration = true
            }
            .keyboardShortcut(",", modifiers: .command)

            MenuItemRow(
                title: "刷新状态",
                icon: "arrow.clockwise",
                shortcutHint: "⌘R"
            ) {
                Task {
                    await store.refresh()
                }
            }
            .keyboardShortcut("r", modifiers: .command)

            MenuItemRow(
                title: "关于 MiBar",
                icon: "info.circle"
            ) {
                isShowingAbout = true
            }

            MenuItemRow(
                title: "退出 MiBar",
                icon: "power",
                shortcutHint: "⌘Q"
            ) {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}

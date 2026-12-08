import SwiftUI

/// 菜单顶部极简状态栏（HomeView 风格：标题 + 实时连接状态胶囊 + 轻量加载指示）
struct LightMenuHeaderView: View {
    @Bindable var store: LightStore

    private var connectionColor: Color {
        store.isConnected ? .green : .orange
    }

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text("MiBar")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            Spacer()

            HStack(spacing: 5) {
                if store.isWorking {
                    ProgressView()
                        .controlSize(.mini)
                        .scaleEffect(0.75)
                        .frame(width: 10, height: 10)
                } else {
                    Circle()
                        .fill(connectionColor)
                        .frame(width: 6, height: 6)
                }

                Text(store.isConnected ? "局域网已连接" : store.statusText)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 3.5)
            .background {
                Capsule(style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        Capsule(style: .continuous)
                            .fill(Color.primary.opacity(0.04))
                    }
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.7)
            }
            .animation(.easeInOut(duration: 0.16), value: store.isWorking)
        }
    }
}

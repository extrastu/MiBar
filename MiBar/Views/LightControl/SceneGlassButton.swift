import SwiftUI

// MARK: - Scene Glass Button (HomeView Squircle Tile)

/// 参考 Apple HomeView 底部方格磁贴设计的快捷场景毛玻璃卡片
struct SceneGlassButton: View {
    let preset: LightPresetItem
    let isSelected: Bool
    let isEnabled: Bool
    let action: () -> Void

    @State private var isHovered = false

    private var compactMeta: String {
        "\(preset.brightness)%"
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    Circle()
                        .fill(
                            isSelected
                                ? preset.accentColor
                                : (isHovered ? preset.accentColor.opacity(0.20) : Color.primary.opacity(0.08))
                        )
                        .frame(width: 28, height: 28)
                        .shadow(
                            color: isSelected ? preset.accentColor.opacity(0.4) : .clear,
                            radius: 6,
                            y: 2
                        )

                    Image(systemName: preset.icon)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(
                            isSelected
                                ? Color.white
                                : (isHovered ? preset.accentColor : .secondary)
                        )
                }

                VStack(spacing: 1) {
                    Text(preset.title)
                        .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                        .lineLimit(1)
                        .foregroundStyle(
                            isSelected || isHovered ? Color.primary : Color.primary.opacity(0.85)
                        )

                    Text(compactMeta)
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .foregroundStyle(
                            isSelected ? preset.accentColor : Color.secondary.opacity(0.8)
                        )
                }
            }
            .padding(.vertical, 9)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .background {
                // 毛玻璃底层材质与色彩浸润
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(
                                isSelected
                                    ? LinearGradient(
                                        colors: [
                                            preset.accentColor.opacity(0.24),
                                            preset.accentColor.opacity(0.10)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    : LinearGradient(
                                        colors: [
                                            Color.primary.opacity(isHovered ? 0.08 : 0.04),
                                            Color.primary.opacity(isHovered ? 0.04 : 0.02)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                            )
                    }
                    .overlay {
                        // 顶部液态玻璃高光反光 (Specular highlight)
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(isSelected ? 0.28 : (isHovered ? 0.22 : 0.14)),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                    }
            }
            .overlay {
                // 玻璃高光反光描边
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: isSelected
                                ? [
                                    preset.accentColor.opacity(0.65),
                                    preset.accentColor.opacity(0.22)
                                ]
                                : [
                                    Color.primary.opacity(isHovered ? 0.22 : 0.12),
                                    Color.primary.opacity(isHovered ? 0.09 : 0.04)
                                ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isSelected ? 1.0 : 0.85
                    )
            }
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .scaleEffect(isHovered && isEnabled ? 1.02 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.8), value: isHovered)
            .animation(.spring(response: 0.25, dampingFraction: 0.78), value: isSelected)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .onHover { hovering in
            isHovered = isEnabled && hovering
        }
        .help("\(preset.title) · \(preset.subtitle)")
    }
}

// MARK: - Light Menu Presets Section

/// HomeView 风格四列场景方格磁贴区块
struct LightMenuPresetsSection: View {
    let store: LightStore

    var body: some View {
        HStack(spacing: 8) {
            ForEach(LightPresetItem.allPresets) { preset in
                let isSelected =
                    store.state.isOn
                    && abs(store.state.brightness - preset.brightness) <= 5
                    && abs(store.state.colorTemperature - preset.colorTemperature) <= 150

                SceneGlassButton(
                    preset: preset,
                    isSelected: isSelected,
                    isEnabled: store.isConfigured
                ) {
                    store.applyPreset(
                        colorTemperature: preset.colorTemperature,
                        brightness: preset.brightness
                    )
                }
            }
        }
        .opacity(store.isConfigured ? (store.state.isOn ? 1 : 0.88) : 0.5)
    }
}

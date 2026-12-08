import AppKit
import Charts
import SwiftUI

/// 历史图表查看的指标类型
enum HistoryChartMetric: String, CaseIterable, Identifiable, Sendable {
    case temperature = "温度"
    case humidity = "湿度"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .temperature: return "thermometer.medium"
        case .humidity: return "humidity"
        }
    }

    var unit: String {
        switch self {
        case .temperature: return "°C"
        case .humidity: return "%"
        }
    }

    var themeColor: Color {
        switch self {
        case .temperature: return .orange
        case .humidity: return .cyan
        }
    }
}

/// 温湿度传感器专属历史趋势图表 Section 组件
struct ThermometerHistoryChartView: View {
    let mac: String
    @Bindable var store: ThermometerStore

    @State private var selectedMetric: HistoryChartMetric = .temperature
    @State private var selectedRange: HistoryTimeRange = .last24Hours
    @State private var hoveredDate: Date? = nil

    var body: some View {
        let currentRecords = store.history(for: mac, range: selectedRange)
        let validRecords = currentRecords.filter { record in
            switch selectedMetric {
            case .temperature: return record.temperature != nil
            case .humidity: return record.humidity != nil
            }
        }
        let currentStats = store.historyStats(from: currentRecords)
        let hoveredRecord: ThermometerHistoryRecord? = hoveredDate.flatMap { date in
            validRecords.min(by: { abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date)) })
        }

        VStack(alignment: .leading, spacing: 8) {
            // MARK: - Header & Controls
            headerControls

            // MARK: - Stats Summary / Hover Readout Bar
            if !currentRecords.isEmpty {
                statsSummaryBar(
                    recordsCount: currentRecords.count,
                    stats: currentStats,
                    hoveredRecord: hoveredRecord
                )
            }

            // MARK: - Chart Content
            chartContainer(validRecords: validRecords, hoveredRecord: hoveredRecord)
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.035))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.07), lineWidth: 0.8)
        }
    }

    // MARK: - Header Controls

    private var headerControls: some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "chart.xyaxis.line")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(selectedMetric.themeColor)
                    Text("环境历史趋势")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.primary)
                }

                Spacer()

                // 指标切换 (温度 / 湿度)
                HStack(spacing: 2) {
                    ForEach(HistoryChartMetric.allCases) { metric in
                        Button {
                            withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
                                selectedMetric = metric
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: metric.icon)
                                    .font(.system(size: 9))
                                Text(metric.rawValue)
                                    .font(.system(size: 10, weight: selectedMetric == metric ? .semibold : .regular))
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2.5)
                            .background {
                                if selectedMetric == metric {
                                    Capsule()
                                        .fill(metric.themeColor.opacity(0.18))
                                }
                            }
                            .foregroundStyle(selectedMetric == metric ? metric.themeColor : .secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(2)
                .background(Capsule().fill(Color.primary.opacity(0.05)))
            }

            // 时间范围选择胶囊 (1小时 / 24小时 / 7天 / 30天)
            HStack(spacing: 4) {
                ForEach(HistoryTimeRange.allCases, id: \.self) { range in
                    Button {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
                            selectedRange = range
                        }
                    } label: {
                        Text(range.rawValue)
                            .font(.system(size: 9.5, weight: selectedRange == range ? .semibold : .regular))
                            .foregroundStyle(selectedRange == range ? .primary : .secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 2.5)
                            .background {
                                if selectedRange == range {
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(Color.primary.opacity(0.1))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(2)
            .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.primary.opacity(0.035)))
        }
    }

    // MARK: - Stats Summary Bar

    private func statsSummaryBar(
        recordsCount: Int,
        stats: ThermometerHistoryStats,
        hoveredRecord: ThermometerHistoryRecord?
    ) -> some View {
        HStack(spacing: 8) {
            if let hoveredRecord {
                let valueText: String = {
                    switch selectedMetric {
                    case .temperature:
                        return hoveredRecord.temperature.map { String(format: "%.1f°C", $0) } ?? "--"
                    case .humidity:
                        return hoveredRecord.humidity.map { String(format: "%.0f%%", $0) } ?? "--"
                    }
                }()

                HStack(spacing: 5) {
                    Circle()
                        .fill(selectedMetric.themeColor)
                        .frame(width: 5, height: 5)

                    Text(valueText)
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(selectedMetric.themeColor)
                        .contentTransition(.numericText())

                    Text("·")
                        .font(.system(size: 9))
                        .foregroundStyle(.tertiary)

                    Text(hoveredRecord.timestamp, format: hoverTimestampFormat(for: selectedRange))
                        .font(.system(size: 9.5, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }

                Spacer()
            } else {
                switch selectedMetric {
                case .temperature:
                    statPill(title: "最低", value: stats.minTemperature.map { String(format: "%.1f°C", $0) } ?? "--")
                    statPill(title: "平均", value: stats.avgTemperature.map { String(format: "%.1f°C", $0) } ?? "--")
                    statPill(title: "最高", value: stats.maxTemperature.map { String(format: "%.1f°C", $0) } ?? "--")
                case .humidity:
                    statPill(title: "最低", value: stats.minHumidity.map { String(format: "%.0f%%", $0) } ?? "--")
                    statPill(title: "平均", value: stats.avgHumidity.map { String(format: "%.0f%%", $0) } ?? "--")
                    statPill(title: "最高", value: stats.maxHumidity.map { String(format: "%.0f%%", $0) } ?? "--")
                }

                Spacer()

                Text("\(recordsCount) 点")
                    .font(.system(size: 8.5))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(height: 15)
        .padding(.horizontal, 2)
    }

    private func statPill(title: String, value: String) -> some View {
        HStack(spacing: 3) {
            Text(title)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
    }

    private func hoverTimestampFormat(for range: HistoryTimeRange) -> Date.FormatStyle {
        switch range {
        case .last1Hour, .last24Hours:
            return .dateTime.hour().minute()
        case .last7Days, .last30Days:
            return .dateTime.month().day().hour().minute()
        }
    }

    // MARK: - Chart Container

    @ViewBuilder
    private func chartContainer(
        validRecords: [ThermometerHistoryRecord],
        hoveredRecord: ThermometerHistoryRecord?
    ) -> some View {
        if validRecords.isEmpty {
            emptyChartPlaceholder
        } else {
            chartView(validRecords: validRecords, hoveredRecord: hoveredRecord)
                .frame(height: 120)
                .padding(.top, 4)
        }
    }

    private func chartView(
        validRecords: [ThermometerHistoryRecord],
        hoveredRecord: ThermometerHistoryRecord?
    ) -> some View {
        let values: [Double] = validRecords.compactMap {
            selectedMetric == .temperature ? $0.temperature : $0.humidity
        }
        let minValue = (values.min() ?? 0)
        let maxValue = (values.max() ?? 100)
        let yDomainPadding = selectedMetric == .temperature ? 1.0 : 3.0
        let yLower = selectedMetric == .humidity ? max(0, minValue - yDomainPadding) : (minValue - yDomainPadding)
        let yUpper = selectedMetric == .humidity ? min(100, maxValue + yDomainPadding) : (maxValue + yDomainPadding)

        let color = selectedMetric.themeColor

        return Chart {
            ForEach(validRecords) { record in
                let val: Double = (selectedMetric == .temperature ? record.temperature : record.humidity) ?? 0

                // 面积渐变
                AreaMark(
                    x: .value("时间", record.timestamp),
                    yStart: .value("基准", yLower),
                    yEnd: .value("数值", val)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(
                    LinearGradient(
                        colors: [color.opacity(0.28), color.opacity(0.01)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                // 折线
                LineMark(
                    x: .value("时间", record.timestamp),
                    y: .value("数值", val)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
            }

            // Hover 悬浮指针标尺
            if let target = hoveredRecord {
                let targetVal = (selectedMetric == .temperature ? target.temperature : target.humidity) ?? 0

                RuleMark(x: .value("选中时间", target.timestamp))
                    .foregroundStyle(color.opacity(0.4))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))

                PointMark(
                    x: .value("选中时间", target.timestamp),
                    y: .value("选中数值", targetVal)
                )
                .symbolSize(36)
                .foregroundStyle(color)
            }
        }
        .chartYScale(domain: yLower...yUpper)
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
                    .foregroundStyle(Color.primary.opacity(0.07))
                AxisTick(stroke: StrokeStyle(lineWidth: 0.5))
                    .foregroundStyle(Color.primary.opacity(0.15))
                AxisValueLabel(format: xAxisFormat(for: selectedRange))
                    .font(.system(size: 8.5, design: .rounded))
                    .foregroundStyle(Color.secondary)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
                    .foregroundStyle(Color.primary.opacity(0.07))
                AxisValueLabel {
                    if let doubleVal = value.as(Double.self) {
                        Text(String(format: selectedMetric == .temperature ? "%.0f°" : "%.0f%%", doubleVal))
                            .font(.system(size: 8, design: .rounded))
                            .foregroundStyle(Color.secondary)
                    }
                }
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geo in
                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let location):
                            guard let plotFrame = proxy.plotFrame else { return }
                            let xPos = location.x - geo[plotFrame].origin.x
                            if let date: Date = proxy.value(atX: xPos) {
                                hoveredDate = date
                            }
                        case .ended:
                            hoveredDate = nil
                        }
                    }
            }
        }
    }

    private func xAxisFormat(for range: HistoryTimeRange) -> Date.FormatStyle {
        switch range {
        case .last1Hour, .last24Hours:
            return .dateTime.hour().minute()
        case .last7Days, .last30Days:
            return .dateTime.month().day()
        }
    }

    // MARK: - Empty State

    private var emptyChartPlaceholder: some View {
        VStack(spacing: 6) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 20))
                .foregroundStyle(.tertiary)
                .padding(.top, 8)

            Text("暂无此时间段的采样记录")
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(.secondary)

            Text("周围蓝牙广播读数到达后将自动绘制连续曲线")
                .font(.system(size: 9))
                .foregroundStyle(.tertiary)
                .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

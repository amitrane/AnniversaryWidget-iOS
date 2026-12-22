import WidgetKit
import SwiftUI

struct RelationshipEntry: TimelineEntry {
    let date: Date
    let startDate: Date
    let years: Int
    let months: Int
    let days: Int
}

struct Provider: TimelineProvider {
    let startDate: Date = {
        var components = DateComponents()
        components.year = 2022
        components.month = 5
        components.day = 24
        components.hour = 11
        components.minute = 35
        components.second = 0
        return Calendar.current.date(from: components) ?? Date()
    }()

    func placeholder(in context: Context) -> RelationshipEntry {
        makeEntry(for: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (RelationshipEntry) -> ()) {
        completion(makeEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RelationshipEntry>) -> ()) {
        let cal = Calendar.current
        let now = Date()

        // 1. Entry for right now
        var entries: [RelationshipEntry] = [makeEntry(for: now)]

        // 2. Schedule an exact entry at the anniversary time-of-day (11:35 AM)
        // so the day count increments in sync with ContentView.swift
        let timeParts = cal.dateComponents([.hour, .minute, .second], from: startDate)
        if let todayRollover = cal.date(
            bySettingHour: timeParts.hour ?? 0,
            minute: timeParts.minute ?? 0,
            second: timeParts.second ?? 0,
            of: now
        ) {
            let nextRollover = todayRollover > now
                ? todayRollover
                : (cal.date(byAdding: .day, value: 1, to: todayRollover) ?? todayRollover)
            entries.append(makeEntry(for: nextRollover))
        }

        // 3. Also keep a midnight safety refresh
        if let nextMidnight = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: now)) {
            entries.append(makeEntry(for: nextMidnight))
        }

        entries.sort { $0.date < $1.date }
        let nextRefresh = entries.count > 1
            ? entries[1].date
            : cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now)!)

        let timeline = Timeline(entries: entries, policy: .after(nextRefresh))
        completion(timeline)
    }

    private func makeEntry(for currentDate: Date) -> RelationshipEntry {
        let components = Calendar.current.dateComponents(
            [.year, .month, .day],
            from: startDate,
            to: currentDate
        )
        return RelationshipEntry(
            date: currentDate,
            startDate: startDate,
            years: components.year ?? 0,
            months: components.month ?? 0,
            days: components.day ?? 0
        )
    }
}

struct AnniversaryWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    // Rich Valentine Red
    private let valentineRed = Color(red: 0.88, green: 0.05, blue: 0.24)

    private var liveTimeAnchor: Date {
        let cal = Calendar.current
        let startOfToday = cal.startOfDay(for: entry.date)
        let timeParts = cal.dateComponents([.hour, .minute, .second], from: entry.startDate)
        let candidate = cal.date(
            bySettingHour: timeParts.hour ?? 0,
            minute: timeParts.minute ?? 0,
            second: timeParts.second ?? 0,
            of: startOfToday
        ) ?? startOfToday

        if candidate > entry.date {
            return cal.date(byAdding: .day, value: -1, to: candidate) ?? startOfToday
        }
        return candidate
    }

    private var formattedSinceDate: String {
        entry.startDate.formatted(.dateTime.day().month(.abbreviated).year())
    }

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(spacing: 4) {
                HStack(alignment: .center, spacing: 6) {
                    HStack(spacing: 3) {
                        Text("Amit")
                        Image(systemName: "heart.fill")
                            .foregroundStyle(valentineRed)
                            .widgetAccentable()
                        Text("Supriya")
                        Text("since")
                            .foregroundStyle(.secondary)
                    }
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Rectangle()
                        .fill(valentineRed.opacity(0.55))
                        .frame(width: 1.5, height: 14)
                        .widgetAccentable()

                    Text(liveTimeAnchor, style: .timer)
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }

                Rectangle()
                    .fill(valentineRed.opacity(0.25))
                    .frame(height: 1)
                    .widgetAccentable()

                HStack(alignment: .center, spacing: 6) {
                    Text("\(entry.years)y \(entry.months)m \(entry.days)d")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(formattedSinceDate)
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .foregroundStyle(valentineRed)
                        .widgetAccentable()
                        .lineLimit(1)
                }
            }

        case .accessoryInline:
            HStack(spacing: 3) {
                Text("Amit")
                Image(systemName: "heart.fill")
                    .widgetAccentable()
                Text("Supriya • \(entry.years)y \(entry.months)m \(entry.days)d")
            }
            .fontWeight(.bold)

        case .systemMedium:
            VStack(spacing: 10) {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text("Amit")
                            Image(systemName: "heart.fill")
                                .foregroundStyle(valentineRed)
                            Text("Supriya")
                        }
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                        Text("since")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(valentineRed)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Rectangle()
                        .fill(valentineRed.opacity(0.45))
                        .frame(width: 2, height: 42)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("HOURS : MIN : SEC")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundStyle(valentineRed)
                            .lineLimit(1)

                        Text(liveTimeAnchor, style: .timer)
                            .font(.system(size: 20, weight: .black, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(width: 122, alignment: .trailing)
                }

                Rectangle()
                    .fill(valentineRed.opacity(0.35))
                    .frame(height: 1)

                HStack(alignment: .firstTextBaseline) {
                    Text("\(entry.years)y \(entry.months)m \(entry.days)d")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Spacer(minLength: 8)

                    Text(formattedSinceDate)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(valentineRed)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 4)

        default:
            Text("\(entry.years)y \(entry.months)m \(entry.days)d")
                .fontWeight(.black)
        }
    }
}

struct AnniversaryWidgetContainerView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        AnniversaryWidgetEntryView(entry: entry)
            .containerBackground(for: .widget) {
                if family == .systemMedium {
                    Color(.systemBackground).opacity(0.72)
                } else {
                    Color.clear
                }
            }
    }
}

struct AnniversaryWidget: Widget {
    let kind: String = "AnniversaryWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            AnniversaryWidgetContainerView(entry: entry)
        }
        .configurationDisplayName("Together Counter")
        .description("Bold transparent split view for Amit & Supriya with Valentine Red accents.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline, .systemMedium])
    }
}

import SwiftUI

struct ContentView: View {
    // Matches your AnniversaryWidget start date
    private let startDate: Date = {
        var components = DateComponents()
        components.year = 2022
        components.month = 5
        components.day = 24
        components.hour = 11
        components.minute = 35
        components.second = 0
        return Calendar.current.date(from: components) ?? Date()
    }()

    private let valentineRed = Color(red: 0.88, green: 0.05, blue: 0.24)
    private let softRose = Color(red: 1.0, green: 0.88, blue: 0.91)

    @State private var currentNoteIndex = 0
    @State private var notePool: [String] = []
    @State private var showFavoritesOnly = false
    @AppStorage("favoriteLoveNotesJSON") private var favoriteLoveNotesJSON: String = "[]"

    private var favoriteNotes: [String] {
        guard let data = favoriteLoveNotesJSON.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([String].self, from: data)
        else { return [] }
        return decoded
    }

    private var activeNotes: [String] {
        if showFavoritesOnly {
            return favoriteNotes.isEmpty ? notePool : favoriteNotes
        }
        return notePool
    }

    var body: some View {
        ZStack {
            // Soft romantic gradient backdrop
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.92, blue: 0.94),
                    Color(red: 0.95, green: 0.85, blue: 0.89),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Live 1-second updating view
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let now = context.date
                let breakdown = Calendar.current.dateComponents(
                    [.year, .month, .day, .hour, .minute, .second],
                    from: startDate,
                    to: now
                )
                let totalDays = Calendar.current.dateComponents([.day], from: startDate, to: now).day ?? 0
                let daysToNextAnniversary = daysUntilNextAnniversary(from: now)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        // MARK: Couple Header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(valentineRed.opacity(0.18))
                                    .frame(width: 124, height: 124)

                                // Shows couplePhoto if added to Assets, otherwise a glowing heart
                                if UIImage(named: "couplePhoto") != nil {
                                    Image("couplePhoto")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 112, height: 112)
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(valentineRed.opacity(0.65), lineWidth: 3)
                                        )
                                } else {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 54))
                                        .foregroundStyle(valentineRed)
                                }
                            }
                            .shadow(color: valentineRed.opacity(0.22), radius: 14, y: 6)

                            HStack(spacing: 6) {
                                Text("Amit")
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(valentineRed)
                                Text("Supriya")
                            }
                            .font(.system(size: 28, weight: .black, design: .rounded))

                            Text("Together since 24 May 2022 • 11:35 AM")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 16)

                        // MARK: Main Split Counter Card (matches your widget!)
                        VStack(spacing: 14) {
                            HStack(spacing: 12) {
                                counterPill(value: breakdown.year ?? 0, label: "YEARS")
                                counterPill(value: breakdown.month ?? 0, label: "MONTHS")
                                counterPill(value: breakdown.day ?? 0, label: "DAYS")
                            }

                            Rectangle()
                                .fill(valentineRed.opacity(0.25))
                                .frame(height: 1)

                            HStack(spacing: 12) {
                                timeTile(value: breakdown.hour ?? 0, label: "HRS")
                                Text(":")
                                    .font(.system(size: 24, weight: .black, design: .monospaced))
                                    .foregroundStyle(valentineRed)
                                    .padding(.bottom, 16)
                                timeTile(value: breakdown.minute ?? 0, label: "MIN")
                                Text(":")
                                    .font(.system(size: 24, weight: .black, design: .monospaced))
                                    .foregroundStyle(valentineRed)
                                    .padding(.bottom, 16)
                                timeTile(value: breakdown.second ?? 0, label: "SEC")
                            }
                        }
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .stroke(valentineRed.opacity(0.22), lineWidth: 1.2)
                        )
                        .shadow(color: valentineRed.opacity(0.08), radius: 16, y: 8)

                        // MARK: Milestones Row
                        HStack(spacing: 14) {
                            milestoneCard(
                                icon: "sparkles",
                                title: "TOTAL DAYS",
                                value: "\(totalDays.formatted())"
                            )
                            milestoneCard(
                                icon: "gift.fill",
                                title: "NEXT ANNIVERSARY",
                                value: daysToNextAnniversary == 0 ? "Today!" : "\(daysToNextAnniversary)d"
                            )
                        }

                        // MARK: Dynamic Love Note Card (Tap, Save, Shuffle)
                        let pool = activeNotes.isEmpty
                            ? generateLoveNotes(now: now, shuffled: false)
                            : activeNotes
                        let safeIndex = currentNoteIndex % max(pool.count, 1)
                        let currentNote = pool[safeIndex]

                        VStack(spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "quote.opening")
                                    .foregroundStyle(valentineRed)

                                Text(showFavoritesOnly && !favoriteNotes.isEmpty ? "Saved Favorites" : "Love Note")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundStyle(valentineRed)

                                Spacer()

                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        showFavoritesOnly.toggle()
                                        currentNoteIndex = 0
                                    }
                                } label: {
                                    Label(
                                        "\(favoriteNotes.count)",
                                        systemImage: showFavoritesOnly ? "heart.fill" : "heart"
                                    )
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundStyle(valentineRed)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(valentineRed.opacity(0.12), in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    currentNoteIndex = (currentNoteIndex + 1) % max(pool.count, 1)
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Text(currentNote)
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.center)
                                        .frame(maxWidth: .infinity)

                                    Text("Tap text for next note")
                                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)

                            HStack(spacing: 12) {
                                Button {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                        toggleFavorite(currentNote)
                                    }
                                } label: {
                                    Label(
                                        isFavorite(currentNote) ? "Saved" : "Save",
                                        systemImage: isFavorite(currentNote) ? "heart.fill" : "heart"
                                    )
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(valentineRed)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(.ultraThinMaterial, in: Capsule())
                                }
                                .buttonStyle(.plain)

                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                        showFavoritesOnly = false
                                        notePool = generateLoveNotes(now: now, shuffled: true)
                                        currentNoteIndex = 0
                                    }
                                } label: {
                                    Label("Shuffle", systemImage: "shuffle")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(.primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(.ultraThinMaterial, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(18)
                        .background(softRose.opacity(0.65), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(valentineRed.opacity(0.2), lineWidth: 1)
                        )
                        .onAppear {
                            if notePool.isEmpty {
                                notePool = generateLoveNotes(now: Date(), shuffled: false)
                            }
                        }

                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    private func isFavorite(_ note: String) -> Bool {
        favoriteNotes.contains(note)
    }

    private func toggleFavorite(_ note: String) {
        var updated = favoriteNotes
        if let index = updated.firstIndex(of: note) {
            updated.remove(at: index)
        } else {
            updated.insert(note, at: 0)
        }
        if let data = try? JSONEncoder().encode(updated),
           let json = String(data: data, encoding: .utf8) {
            favoriteLoveNotesJSON = json
        }
    }

    private func generateLoveNotes(now: Date, shuffled: Bool) -> [String] {
        let cal = Calendar.current
        let parts = cal.dateComponents([.year, .month, .day], from: startDate, to: now)
        let years = max(parts.year ?? 0, 0)
        let months = max(parts.month ?? 0, 0)
        let days = max(parts.day ?? 0, 0)
        let totalDays = max(cal.dateComponents([.day], from: startDate, to: now).day ?? 0, 0)

        let hour = cal.component(.hour, from: now)
        let greeting: String = {
            switch hour {
            case 5..<12: return "Good morning, Supriya"
            case 12..<17: return "Thinking of you this afternoon, Supriya"
            case 17..<22: return "Golden evening thought for Supriya"
            default: return "Late-night smile for Supriya"
            }
        }()

        let daySeed = cal.ordinality(of: .day, in: .year, for: now) ?? 1

        let openers = [
            "Every second with you",
            "Across \(totalDays.formatted()) days together",
            "Through \(years)y \(months)m \(days)d",
            "\(greeting) — every mile with you"
        ]
        let middles = [
            "feels calmer, warmer, and more real",
            "turns ordinary days into my favorite stories",
            "reminds me why you are my home",
            "keeps me falling for you all over again"
        ]
        let closers = [
            "from Amit to you.",
            "today and always.",
            "— forever your favorite teammate.",
            "one heartbeat at a time."
        ]

        var notes: [String] = [
            "\(greeting) — \(totalDays.formatted()) days of us and counting.",
            "Milestone check: \(years) years, \(months) months, and \(days) days since 24 May 2022."
        ]

        for offset in 0..<6 {
            let o = openers[(daySeed + offset) % openers.count]
            let m = middles[(daySeed * 2 + offset) % middles.count]
            let c = closers[(daySeed * 3 + offset) % closers.count]
            notes.append("\(o) \(m), \(c)")
        }

        let remainderToHundred = 100 - (totalDays % 100)
        if remainderToHundred == 100 {
            notes.insert("Happy \(totalDays.formatted())-day milestone, Supriya!", at: 0)
        } else if remainderToHundred <= 14 {
            notes.append("Only \(remainderToHundred) days until your next 100-day milestone.")
        }

        return shuffled ? notes.shuffled() : notes
    }

    private func counterPill(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .monospacedDigit()
            Text(label)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(valentineRed)
        }
        .frame(maxWidth: .infinity)
    }

    private func timeTile(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text(String(format: "%02d", value))
                .font(.system(size: 28, weight: .black, design: .monospaced))
                .foregroundStyle(.primary)
                .monospacedDigit()
            Text(label)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func milestoneCard(icon: String, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(valentineRed)

            Text(title)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(valentineRed.opacity(0.18), lineWidth: 1)
        )
    }

    private func daysUntilNextAnniversary(from now: Date) -> Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let year = cal.component(.year, from: today)

        var comps = DateComponents()
        comps.year = year
        comps.month = 5
        comps.day = 24

        guard var next = cal.date(from: comps) else { return 0 }
        if next < today {
            comps.year = year + 1
            next = cal.date(from: comps) ?? next
        }
        return cal.dateComponents([.day], from: today, to: next).day ?? 0
    }
}

#Preview {
    ContentView()
}


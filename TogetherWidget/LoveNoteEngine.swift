import Foundation

struct LoveNoteEngine {
    static func generateNotes(
        partnerA: String = "Amit",
        partnerB: String = "Supriya",
        startDate: Date,
        now: Date = Date(),
        shuffled: Bool = false
    ) -> [String] {
        let cal = Calendar.current
        let parts = cal.dateComponents([.year, .month, .day], from: startDate, to: now)
        let years = max(parts.year ?? 0, 0)
        let months = max(parts.month ?? 0, 0)
        let days = max(parts.day ?? 0, 0)
        let totalDays = max(cal.dateComponents([.day], from: startDate, to: now).day ?? 0, 0)

        let hour = cal.component(.hour, from: now)
        let timeGreeting: String = {
            switch hour {
            case 5..<12: return "Good morning, \(partnerB)"
            case 12..<17: return "Thinking of you this afternoon, \(partnerB)"
            case 17..<22: return "Golden evening thought for \(partnerB)"
            default: return "Late-night smile for \(partnerB)"
            }
        }()

        let daySeed = cal.ordinality(of: .day, in: .year, for: now) ?? 1

        let openers = [
            "Every second with you",
            "Across \(totalDays.formatted()) days together",
            "Through \(years)y \(months)m \(days)d",
            "\(timeGreeting) — every mile with you"
        ]

        let middles = [
            "feels calmer, warmer, and more real",
            "turns ordinary days into my favorite stories",
            "reminds me why you are my home",
            "keeps me falling for you all over again"
        ]

        let closers = [
            "from \(partnerA) to you.",
            "today and always.",
            "— forever your favorite teammate.",
            "one heartbeat at a time."
        ]

        var notes: [String] = [
            "\(timeGreeting) — \(totalDays.formatted()) days of us and counting.",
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
            notes.insert("Happy \(totalDays.formatted())-day milestone, \(partnerB)!", at: 0)
        } else if remainderToHundred <= 14 {
            notes.append("Only \(remainderToHundred) days until your next 100-day milestone.")
        }

        return shuffled ? notes.shuffled() : notes
    }
}

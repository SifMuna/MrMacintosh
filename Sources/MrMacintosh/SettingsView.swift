import SwiftUI

struct SettingsView: View {
    @AppStorage("clickThreshold") private var threshold: Int = 200

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Clicks needed to summon Mr. Macintosh:")

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Slider(
                        value: Binding(get: { Double(threshold) },
                                       set: { threshold = Int($0) }),
                        in: 1...1000,
                        step: 1
                    )
                    Stepper("", value: $threshold, in: 1...1000)
                        .labelsHidden()
                }
                HStack {
                    Text("1")
                    Spacer()
                    Text("500")
                    Spacer()
                    Text("1000")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            HStack {
                Text("\(threshold) clicks  ·  \(rarity(threshold))")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Done") { NSApp.keyWindow?.close() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 340)
    }

    private func rarity(_ n: Int) -> String {
        switch n {
        case 1...10:   return "he barely stays hidden"
        case 11...50:  return "very frequent — great for demos"
        case 51...150: return "frequent"
        case 151...400: return "moderate — a pleasant surprise"
        case 401...700: return "rare — he's shy"
        default:        return "very rare — original Mac behavior"
        }
    }
}

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var model: LibraryModel
    @State private var page = 0

    private let pages: [Page] = [
        Page(symbol: "keyboard", title: "Welcome to GlassKeys",
             body: "Every note you copy becomes a card on your keyboard. No item limit — text, links and images all live in one library."),
        Page(symbol: "gearshape", title: "Add the keyboard",
             body: "Settings → General → Keyboard → Keyboards → Add New Keyboard… → GlassKeys."),
        Page(symbol: "lock.open", title: "Allow Full Access",
             body: "Tap GlassKeys → Allow Full Access. Without it iOS blocks clipboard access and the keyboard can only say \u{201C}No notes pasted.\u{201D}"),
        Page(symbol: "hand.tap", title: "Start pasting",
             body: "Open any text field, tap the globe to switch to GlassKeys, then copy something. It shows up as a card instantly.")
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.09), Color.black],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 26) {
                Spacer()

                Image(systemName: pages[page].symbol)
                    .font(.system(size: 54, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                    .frame(height: 70)

                Text(pages[page].title)
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)

                Text(pages[page].body)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { i in
                        Circle()
                            .fill(i == page ? Color.accentColor : Color.white.opacity(0.25))
                            .frame(width: 8, height: 8)
                    }
                }

                HStack(spacing: 12) {
                    if page > 0 {
                        Button {
                            withAnimation(.snappy) { page -= 1 }
                        } label: {
                            Text("Back")
                                .font(.subheadline.weight(.semibold))
                                .frame(height: 50)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                        .glassPanel(cornerRadius: 25)
                    }
                    Button {
                        if page < pages.count - 1 {
                            withAnimation(.snappy) { page += 1 }
                        } else {
                            withAnimation(.snappy) { model.hasSeenOnboarding = true }
                        }
                    } label: {
                        Text(page < pages.count - 1 ? "Next" : "Get started")
                            .font(.subheadline.weight(.semibold))
                            .frame(height: 50)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .glassPanel(cornerRadius: 25, tint: Color.accentColor.opacity(0.35), interactive: true)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
    }

    struct Page {
        let symbol: String
        let title: String
        let body: String
    }
}

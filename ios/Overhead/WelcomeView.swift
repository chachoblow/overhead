import SwiftUI

/// First launch only: what setup needs, before the Bluetooth prompt.
struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(spacing: 20) {
                        Image("Mark")
                            .resizable()
                            .frame(width: 84, height: 84)
                            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                            .accessibilityHidden(true)
                        Text("Set up your Overhead")
                            .font(.plex(.title, medium: true))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: 22) {
                        item("powerplug", "Plug it in", "Its display says SETUP when it's ready for this iPhone.")
                        item("iphone", "Stay close", "You'll type a 6-digit code from its display.")
                        item("wifi", "Have your Wi-Fi password", "It needs a 2.4 GHz network.")
                        item("location", "Share this iPhone's location", "Your Overhead tracks satellites from here. It's stored on the device only.")
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 48)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button("Find My Overhead", action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
        }
        .background(Color.pageBackground)
    }

    private func item(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .light))
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.plex(.body, medium: true))
                Text(detail).font(.plex(.subheadline)).foregroundStyle(Color.pageSecondary)
            }
        }
    }
}

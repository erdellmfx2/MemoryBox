import SwiftUI

/// A Blender-authored walnut writing frame with native journal controls in its opening.
struct FramedJournalComposer: View {
    @Bindable var viewModel: JournalViewModel

    var body: some View {
        JournalComposerPanel(viewModel: viewModel, showsBackground: false)
            .frame(width: 340)
            .padding(.horizontal, 72)
            .padding(.vertical, 48)
            .background(.black.opacity(0.13), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                Image("JournalWindowFrame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 560, height: 684)
                    .shadow(color: .black.opacity(0.34), radius: 20, x: 0, y: 18)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .top) {
                Label("Begin a memory", systemImage: "text.cursor")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.38), in: Capsule())
                    .offset(y: 46)
                    .allowsHitTesting(false)
            }
            .frame(width: 620, height: 740)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Write it down in a walnut window frame")
    }
}

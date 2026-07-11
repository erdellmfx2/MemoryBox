import SwiftUI

/// Places the interactive calendar behind a foreground render of the Blender-authored molded-window asset.
struct FramedDatePicker: View {
    @Bindable var viewModel: JournalViewModel

    var body: some View {
        DatePickerView(viewModel: viewModel)
            // The native calendar is deliberately narrower than the frame's
            // clear opening, so every weekday and outer date stays visible.
            .frame(width: 440)
            .frame(width: 700, height: 650, alignment: .top)
            .overlay {
                Image("PickerWindowFrame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 630, height: 650)
                    // Rendering the trim above the native control makes the
                    // calendar read as a view through the opening, not an inset.
                    .shadow(color: .black.opacity(0.28), radius: 12, x: 0, y: 13)
                    .shadow(color: .white.opacity(0.32), radius: 3, x: 0, y: -2)
                    .allowsHitTesting(false)
                    .offset(y: -96)
            }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Date picker in a molded window frame")
    }
}

#Preview {
    FramedDatePicker(viewModel: JournalViewModel())
        .padding()
        .environment(JournalViewModel())
}

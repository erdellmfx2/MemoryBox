import SwiftUI

struct RightWallView: View {
    @Bindable var viewModel: JournalViewModel

    private var textBinding: Binding<String> {
        Binding(get: { viewModel.currentEntry.text }, set: viewModel.updateText)
    }

    var body: some View {
        VStack(spacing: 18) {
            Text("Make an Entry")
                .font(.title)
            TextField("Title", text: Binding(get: { viewModel.currentEntry.title }, set: viewModel.updateTitle))
                .textFieldStyle(.roundedBorder)
            TextEditor(text: textBinding)
                .frame(width: 360, height: 190)
                .padding(8)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding()
        .glassBackgroundEffect()
    }
}

#Preview {
    RightWallView(viewModel: JournalViewModel())
}

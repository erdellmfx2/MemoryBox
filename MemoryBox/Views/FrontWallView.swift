import SwiftUI

struct FrontWallView: View {
    @Bindable var viewModel: JournalViewModel
    
    var body: some View {
        VStack {
            Text("Select Date")
                .font(.extraLargeTitle)
                .padding()
            
            DatePicker("Date", selection: $viewModel.selectedDate, displayedComponents: [.date])
                .datePickerStyle(.graphical)
                .frame(width: 400)
                .padding()
                .glassBackgroundEffect()
            
            Text(viewModel.hasMeaningfulEntry(on: viewModel.selectedDate) ? "Entry Exists" : "No Entry")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .onChange(of: viewModel.selectedDate) {
            viewModel.updateSelection(date: viewModel.selectedDate)
        }
    }
}

#Preview {
    FrontWallView(viewModel: JournalViewModel())
}

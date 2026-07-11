import SwiftUI

struct LeftWallView: View {
    @Bindable var viewModel: JournalViewModel
    
    let columns = [
        GridItem(.adaptive(minimum: 150))
    ]
    
    var body: some View {
        VStack {
            Text("Memories")
                .font(.title)
                .padding()
            
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(viewModel.currentEntry.imagePaths, id: \.self) { path in
                        AsyncImage(url: URL(string: path)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 150, height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if viewModel.currentEntry.imagePaths.isEmpty {
                        ContentUnavailableView(
                            "Add photos from the main window",
                            systemImage: "photo.badge.plus"
                        )
                        .frame(width: 220, height: 150)
                    }
                }
                .padding()
            }
        }
        .frame(width: 600, height: 400)
        .glassBackgroundEffect()
    }
}

#Preview {
    LeftWallView(viewModel: JournalViewModel())
}

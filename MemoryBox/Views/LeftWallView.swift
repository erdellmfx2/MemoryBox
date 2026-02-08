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
                    if let entry = viewModel.currentEntry {
                        ForEach(entry.imagePaths, id: \.self) { path in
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
                        
                        // Placeholder add button
                        Button(action: {
                           // Add mock image
                           viewModel.addImage(path: "https://picsum.photos/200")
                        }) {
                            VStack {
                                Image(systemName: "plus")
                                    .font(.largeTitle)
                                Text("Add Photo")
                            }
                            .frame(width: 150, height: 150)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    } else {
                        Text("No entry selected")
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

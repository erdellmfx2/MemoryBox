import SwiftUI

struct CeilingView: View {
    @Bindable var viewModel: JournalViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            if let weather = viewModel.currentWeather {
                Image(weather.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 600, height: 600)
                    .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
                    .shadow(color: .black.opacity(0.5), radius: 30)
            } else {
                ProgressView()
                    .frame(width: 600, height: 600)
            }
        }
        .background(Color.clear)
    }
    
    func iconName(for condition: String) -> String {
        switch condition {
        case "Sunny": return "sun.max.fill"
        case "Rainy": return "cloud.rain.fill"
        case "Cloudy": return "cloud.fill"
        case "Snowy": return "snow"
        default: return "sun.max"
        }
    }
}

#Preview {
    CeilingView(viewModel: JournalViewModel())
}

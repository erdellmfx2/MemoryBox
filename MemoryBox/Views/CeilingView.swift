import SwiftUI

struct CeilingView: View {
    @Bindable var viewModel: JournalViewModel
    
    var body: some View {
        HStack(spacing: 30) {
            if let weather = viewModel.currentWeather {
                Image(systemName: iconName(for: weather.condition))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .foregroundStyle(.primary)
                
                VStack(alignment: .leading) {
                    Text("\(weather.temperature)°")
                        .font(.system(size: 80))
                        .fontWeight(.bold)
                    
                    Text(weather.condition)
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                }
            } else {
                ProgressView()
            }
        }
        .padding(50)
        // No glass background, making it floating elements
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

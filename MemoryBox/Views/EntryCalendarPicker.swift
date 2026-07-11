import SwiftUI

/// A calendar grid that can visually mark days that already have a saved memory.
struct EntryCalendarPicker: View {
    @Bindable var viewModel: JournalViewModel
    @State private var displayedMonth = Calendar.current.startOfMonth(for: .now)

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    private let symbols = Calendar.current.veryShortWeekdaySymbols

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    displayedMonth = calendar.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                } label: {
                    Image(systemName: "chevron.left")
                }

                Spacer()

                Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                    .font(.headline.weight(.semibold))

                Spacer()

                Button {
                    let nextMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                    guard nextMonth <= calendar.startOfMonth(for: .now) else { return }
                    displayedMonth = nextMonth
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(displayedMonth >= calendar.startOfMonth(for: .now))
            }
            .buttonStyle(.bordered)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(symbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                }

                ForEach(monthSlots.indices, id: \.self) { index in
                    if let day = monthSlots[index] {
                        dayButton(for: day)
                    } else {
                        Color.clear.frame(height: 38)
                    }
                }
            }
        }
        .padding(16)
        .background(.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onChange(of: viewModel.selectedDate) { _, date in
            displayedMonth = calendar.startOfMonth(for: date)
        }
    }

    private var monthSlots: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) else {
            return []
        }
        let leadingDays = calendar.component(.weekday, from: firstDay) - 1
        var slots = Array(repeating: Optional<Date>.none, count: leadingDays)
        slots += range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: firstDay) }
        while slots.count % 7 != 0 { slots.append(nil) }
        return slots
    }

    @ViewBuilder
    private func dayButton(for date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: viewModel.selectedDate)
        let hasEntry = viewModel.hasMeaningfulEntry(on: date)
        let isFuture = date > Date()

        Button {
            viewModel.updateSelection(date: date)
        } label: {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.accentColor : .clear)
                Circle()
                    .stroke(hasEntry ? Color.green : .clear, lineWidth: 2)
                Text("\(calendar.component(.day, from: date))")
                    .font(.callout.weight(isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? Color.white : isFuture ? Color.primary.opacity(0.25) : Color.primary)
                if hasEntry && !isSelected {
                    Circle()
                        .fill(.green)
                        .frame(width: 5, height: 5)
                        .offset(y: 13)
                }
            }
            .frame(height: 38)
        }
        .buttonStyle(.plain)
        .disabled(isFuture || viewModel.isRecordingVoice || viewModel.isPlayingVoice)
    }
}

private extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        self.date(from: dateComponents([.year, .month], from: date)) ?? date
    }
}

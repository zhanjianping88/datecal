//
//  ContentView.swift
//  Date Calculator
//
//  Created by Jianping on 2026/8/15.
//

import SwiftUI

struct ContentView: View {
    @State private var startDate = Date()
    @State private var dayInput = "1"
    @State private var dayDirection: DayDirection = .after
    @State private var rangeStartDate = Date()
    @State private var rangeEndDate = Date()
    @FocusState private var isDayInputFocused: Bool

    private let service = DateCalculationService()
    private let configuration: AppLaunchConfiguration

    init(configuration: AppLaunchConfiguration = .default) {
        self.configuration = configuration
        _startDate = State(initialValue: configuration.startDate)
        _dayInput = State(initialValue: configuration.dayInput)
        _dayDirection = State(initialValue: configuration.dayDirection)
        _rangeStartDate = State(initialValue: configuration.rangeStartDate)
        _rangeEndDate = State(initialValue: configuration.rangeEndDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if configuration.visibleSection != .betweenOnly {
                        offsetCard
                    }

                    if configuration.visibleSection != .offsetOnly {
                        daysBetweenCard
                    }
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isDayInputFocused = false
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DateCal")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)

            Text("Simple date calculations")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 4)
    }

    private var offsetCard: some View {
        CalculatorCard(title: "Days After / Before") {
            VStack(alignment: .leading, spacing: 18) {
                LabeledDatePicker(
                    title: "Start Date",
                    selection: $startDate
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("Days")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    TextField(
                        "Enter number of days",
                        text: Binding(
                            get: { dayInput },
                            set: { dayInput = $0.filter(\.isNumber) }
                        )
                    )
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .focused($isDayInputFocused)
                    .accessibilityLabel("Days")
                    .accessibilityIdentifier("daysInput")
                }

                Picker("Direction", selection: $dayDirection) {
                    ForEach(DayDirection.allCases) { direction in
                        Text(direction.title).tag(direction)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("After or Before")

                ResultBlock(
                    value: offsetResultText,
                    caption: offsetCaptionText,
                    accessibilityValue: offsetAccessibilityValue,
                    identifier: "offsetResult"
                )
            }
        }
    }

    private var daysBetweenCard: some View {
        CalculatorCard(title: "Days Between") {
            VStack(alignment: .leading, spacing: 18) {
                LabeledDatePicker(
                    title: "Start Date",
                    selection: $rangeStartDate
                )

                LabeledDatePicker(
                    title: "End Date",
                    selection: $rangeEndDate
                )

                ResultBlock(
                    value: service.daysBetweenText(from: rangeStartDate, to: rangeEndDate),
                    caption: "Updates automatically",
                    accessibilityValue: service.daysBetweenAccessibilityText(from: rangeStartDate, to: rangeEndDate),
                    identifier: "betweenResult"
                )
            }
        }
    }

    private var parsedDays: Int? {
        guard !dayInput.isEmpty else {
            return nil
        }

        return Int(dayInput)
    }

    private var offsetResultText: String {
        guard !dayInput.isEmpty else {
            return "Enter number of days"
        }

        guard let parsedDays else {
            return "Enter a valid number of days"
        }

        let resultDate = service.date(byAdjusting: startDate, days: parsedDays, direction: dayDirection)
        return service.formattedDate(resultDate)
    }

    private var offsetCaptionText: String? {
        guard let parsedDays else {
            return "Result updates automatically"
        }

        let resultDate = service.date(byAdjusting: startDate, days: parsedDays, direction: dayDirection)

        if service.isToday(resultDate) {
            return "Today"
        }

        return "\(parsedDays) \(parsedDays == 1 ? "day" : "days") \(dayDirection.title.lowercased())"
    }

    private var offsetAccessibilityValue: String {
        guard let parsedDays else {
            return offsetResultText
        }

        let resultDate = service.date(byAdjusting: startDate, days: parsedDays, direction: dayDirection)
        let formattedStartDate = service.formattedDate(startDate)
        let formattedResultDate = service.formattedDate(resultDate)

        return "\(formattedStartDate), \(parsedDays) \(parsedDays == 1 ? "day" : "days") \(dayDirection.title.lowercased()), result \(formattedResultDate)"
    }
}

private struct CalculatorCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            content
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
    }
}

private struct LabeledDatePicker: View {
    let title: String
    @Binding var selection: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            DatePicker(
                title,
                selection: $selection,
                displayedComponents: .date
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityLabel(title)
        }
    }
}

private struct ResultBlock: View {
    let value: String
    let caption: String?
    let accessibilityValue: String
    let identifier: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Result")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.75)
                .lineLimit(3)
                .accessibilityLabel("Result")
                .accessibilityValue(accessibilityValue)
                .accessibilityIdentifier(identifier)

            if let caption {
                Text(caption)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

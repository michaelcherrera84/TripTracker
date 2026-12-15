//
//  AddStopSheetView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/30/26.
//

import CoreLocation
import MapKit
import SwiftData
import SwiftUI

struct TipDraft: Identifiable {
    let id = UUID()
    var amount = ""
    var type: TipType?
}

struct AddStopSheetView: View {
    let location: CLLocation
    let trip: Trip
    let deliveryMode: Bool
    let company: Company?

    private var totalTips: Decimal {
        tips.reduce(Decimal.zero) { total, tip in
            total + (parseTipAmount(tip.amount) ?? 0)
        }
    }

    @Query private var places: [Place]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(TripManager.self) private var tripManager

    @State private var stopName = ""
    @State private var stopAddress = ""
    @State private var place: Place?
    @State private var rating = 0
    @State private var stopNotes = ""

    @State private var showAdditionalTipSheet = false
    @State private var showAlert = false

    @State private var tips: [TipDraft] = [TipDraft()]

    @FocusState private var nameFocused
    @FocusState private var addressFocused

    var searchNames: [Place] {
        guard !stopName.isEmpty else { return [] }
        return places.filter { $0.name.localizedStandardContains(stopName) }
    }

    var searchAddresses: [Place] {
        guard !stopAddress.isEmpty else { return [] }
        return places.filter {
            $0.address.localizedStandardContains(stopAddress)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Location") {
                    TextField(
                        "Name",
                        text: Binding(
                            get: { stopName },
                            set: {
                                stopName = $0
                                place = nil
                            }
                        )
                    )
                    .focused($nameFocused)

                    ZStack {
                        VStack {
                            TextField(
                                stopAddress.isEmpty ? "Address" : stopAddress,
                                text: Binding(
                                    get: { stopAddress },
                                    set: {
                                        stopAddress = $0
                                        place = nil
                                    }
                                ),
                                axis: .vertical
                            )
                            .task {
                                if stopAddress.isEmpty {
                                    stopAddress =
                                        await tripManager.getFullAddress(
                                            location
                                        )
                                }
                            }
                            .focused($addressFocused)

                            if !stopAddress.isEmpty && place == nil
                                && searchAddresses.count > 0 && addressFocused
                            {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Frequent Location")
                                        .font(.caption)

                                    ForEach(searchAddresses) { place in
                                        Button {
                                            self.place = place
                                            stopName = place.name
                                            stopAddress = place.address
                                        } label: {
                                            Text(place.name)
                                                .padding(.horizontal, 10)
                                                .foregroundStyle(.blue)
                                                .frame(
                                                    maxWidth: .infinity,
                                                    maxHeight: .infinity,
                                                    alignment: .leading
                                                )
                                        }
                                        .buttonStyle(.plain)

                                        if place.id != searchAddresses.last?.id
                                        {
                                            Divider()
                                        }
                                    }
                                }
                                .background(.background)
                            }
                        }

                        if !stopName.isEmpty && place == nil
                            && searchNames.count > 0 && nameFocused
                        {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Frequent Location")
                                    .font(.caption)

                                ForEach(searchNames) { place in
                                    Button {
                                        self.place = place
                                        stopName = place.name
                                        stopAddress = place.address
                                    } label: {
                                        Text(place.name)
                                            .padding(.horizontal, 10)
                                            .foregroundStyle(.blue)
                                            .frame(
                                                maxWidth: .infinity,
                                                maxHeight: .infinity,
                                                alignment: .leading
                                            )
                                    }
                                    .buttonStyle(.plain)

                                    if place.id != searchNames.last?.id {
                                        Divider()
                                    }
                                }
                            }
                            .background(.background)
                        }
                    }
                }

                if deliveryMode {
                    Section("Tips") {
                        if tips.count == 1 {
                            HStack {
                                TextField("Amount", text: $tips[0].amount)
                                    .keyboardType(.decimalPad)

                                Divider()

                                Picker("Type", selection: $tips[0].type) {
                                    ForEach(TipType.allCases, id: \.self) {
                                        type in
                                        Text(type.rawValue)
                                            .tag(type as TipType?)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }

                            Button("Add aditional tips") {
                                tips.append(TipDraft())
                                showAdditionalTipSheet = true
                            }
                        } else {
                            HStack {
                                Text(totalTips, format: .currency(code: "USD"))

                                Spacer()

                                Button("Add/Remove") {
                                    showAdditionalTipSheet = true
                                }
                            }
                        }
                    }
                }

                Section("Rating") {
                    RatingView(rating: $rating)
                }

                Section("Notes") {
                    TextEditor(text: $stopNotes)
                        .frame(height: 110)
                }
            }
            .navigationTitle("Add a Stop")
            .navigationBarTitleDisplayMode(.inline)
            .presentationDetents([.medium, .large])
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", role: .confirm) {
                        guard areTipsValid else {
                            showAlert = true
                            return
                        }

                        let name = stopName.trimmingCharacters(in: .whitespaces)
                        let address = stopAddress.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )
                        let notes = stopNotes.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        let stop = Stop(
                            arrival: .now,
                            latitude: location.coordinate.latitude,
                            longitude: location.coordinate.longitude,
                            name: name.isEmpty ? nil : name,
                            address: address.isEmpty ? nil : address,
                            rating: rating == 0 ? nil : rating,
                            notes: notes.isEmpty ? nil : notes,
                            trip: trip
                        )

                        stop.tips = tips.compactMap { draft in
                            let amount = draft.amount.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )

                            guard !amount.isEmpty,
                                let value = parseTipAmount(amount),
                                let type = draft.type
                            else {
                                return nil
                            }

                            return Tip(value: value, type: type)
                        }

                        try? tripManager.addStop(
                            stop,
                            context: modelContext,
                            deliveryMode: deliveryMode,
                            company: company
                        )
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .alert("Invalid Tip", isPresented: $showAlert) {

                    } message: {
                        Text(
                            "Please enter a valid dollar amount. If you do not want to enter a tip, you may leave the field blank."
                        )
                    }
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .destructive) {
                        tripManager.isStopped.toggle()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
            }
        }
        .onAppear {
            if let closestPlace = tripManager.findClosestPlace(
                to: location,
                context: modelContext
            ) {
                stopName = closestPlace.name
                stopAddress = closestPlace.address
                place = closestPlace
            }
        }
        .presentationBackground(.windowBackground)
        .sheet(isPresented: $showAdditionalTipSheet) {
            NavigationStack {
                List {
                    Section {
                        ForEach($tips) { $tip in
                            HStack {
                                TextField("Amount", text: $tip.amount)
                                    .keyboardType(.decimalPad)

                                Divider()

                                Picker("Type", selection: $tip.type) {
                                    ForEach(TipType.allCases, id: \.self) {
                                        type in
                                        Text(type.rawValue)
                                            .tag(type as TipType?)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                        .onDelete { offsets in
                            let removableOffsets = offsets.filter { $0 != 0 }

                            for index in removableOffsets.sorted(by: >) {
                                tips.remove(at: index)
                            }
                        }

                        Button {
                            tips.append(TipDraft())
                        } label: {
                            Label("Add Tip", systemImage: "plus")
                        }
                    } header: {
                        Text("Tips")
                    } footer: {
                        Text("Swipe left on an additional tip to remove it.")
                    }
                }
                .listStyle(.insetGrouped)
                .navigationTitle("Edit Tips")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            showAdditionalTipSheet = false
                        }
                    }
                }
            }
        }
    }

    /// Converts a user-entered tip amount into a nonnegative decimal value.
    ///
    /// The input may include surrounding whitespace, dollar signs, or commas.
    /// After those characters are removed, the amount must contain digits and
    /// may include a decimal point followed by up to two digits.
    ///
    /// - Parameter amount: The tip amount text to parse.
    /// - Returns: The parsed amount, or `nil` if the input is empty, malformed,
    ///   or cannot be represented as a decimal.
    private func parseTipAmount(_ amount: String) -> Decimal? {
        let cleaned =
            amount
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleaned.isEmpty,
            cleaned.range(
                of: #"^\d+(\.\d{0,2})?$"#,
                options: .regularExpression
            ) != nil,
            let value = Decimal(
                string: cleaned,
                locale: Locale(identifier: "en_US")
            ),
            value >= 0
        else {
            return nil
        }

        return value
    }

    /// Indicates whether every entered tip amount is blank or can be parsed as a valid amount.
    private var areTipsValid: Bool {
        tips.allSatisfy { tip in
            let amount = tip.amount.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            return amount.isEmpty || parseTipAmount(amount) != nil
        }
    }
}

#Preview {
    let trip = PreviewTrip.make()

    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Place.self,
        configurations: config
    )

    container.mainContext.insert(PreviewPlace.make())
    container.mainContext.insert(
        Place(
            name: "Apple Test",
            address: "123 Main St",
            latitude: 1.1,
            longitude: 1.1
        )
    )

    return AddStopSheetView(
        location: CLLocation(
            latitude: trip.stops[0].latitude,
            longitude: trip.stops[0].longitude
        ),
        trip: trip,
        deliveryMode: true,
        company: nil
    )
    .modelContainer(container)
    .environment(TripManager())
}

//
//  AddEditCompanyView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/10/26.
//

import SwiftData
import SwiftUI

struct AddEditCompanyView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var company: Company?

    @State private var companyName: String
    @State private var companyAddress: String
    @State private var companyPhone: String
    @State private var companyEmail: String

    init(company: Company? = nil) {
        self.company = company
        _companyName = State(initialValue: company?.name ?? "")
        _companyAddress = State(initialValue: company?.address ?? "")
        _companyPhone = State(initialValue: company?.phone ?? "")
        _companyEmail = State(initialValue: company?.email ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                FormField("Name") {
                    TextField("Required", text: $companyName)
                        .padding(.leading, 10)
                }

                FormField("Address") {
                    TextEditor(text: $companyAddress)
                        .padding(.leading, 8)
                        .frame(height: 75)
                }

                FormField("Phone") {
                    TextField("", text: $companyPhone)
                        .keyboardType(.phonePad)
                        .padding(.leading, 10)
                }

                FormField("Email") {
                    TextField("", text: $companyEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .padding(.leading, 10)
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", role: .confirm) {
                        save()
                        dismiss()
                    }
                    .disabled(
                        companyName.trimmingCharacters(in: .whitespaces).isEmpty
                    )
                }
            }
            .navigationTitle(company != nil ? "Edit Company" : "Add Company")
        }
    }

    private func save() {
        let name = companyName.trimmingCharacters(in: .whitespaces)
        let address = companyAddress.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let email = companyEmail.trimmingCharacters(in: .whitespaces)

        if let company {
            company.name = name
            company.address = address.isEmpty ? nil : address
            company.phone = companyPhone.isEmpty ? nil : companyPhone
            company.email = email.isEmpty ? nil : email
        } else {
            let newCompany = Company(name: name)
            newCompany.address = address.isEmpty ? nil : address
            newCompany.phone = companyPhone.isEmpty ? nil : companyPhone
            newCompany.email = email.isEmpty ? nil : email
            modelContext.insert(newCompany)
        }
    }
}

#Preview {
    AddEditCompanyView(company: PreviewCompanies.DoorDash.company)
    //    AddEditCompanyView(company: nil)
}

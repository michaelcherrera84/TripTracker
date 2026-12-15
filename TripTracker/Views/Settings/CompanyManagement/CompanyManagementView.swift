//
//  CompanyManagementView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/10/26.
//

import SwiftData
import SwiftUI

struct CompanyManagementView: View {
    @Query(sort: \Company.name) var companies: [Company]

    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Add new company...", destination: AddEditCompanyView(company: nil))
                    .foregroundStyle(.blue)
                    .navigationLinkIndicatorVisibility(.hidden)

                ForEach(companies) {company in
                    NavigationLink(company.name, destination: AddEditCompanyView(company: company))
                }
            }
            .navigationTitle("Manage Companies")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Company.self,
        configurations: config
    )

    let testCompany = PreviewCompany.make()
    container.mainContext.insert(testCompany)

    return CompanyManagementView()
        .modelContainer(container)
}

//
//  FormField.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/11/26.
//

import SwiftUI

struct FormField<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    init(_ label: String, content: @escaping () -> Content) {
        self.label = label
        self.content = content
    }

    var body: some View {
        HStack {
            Text(label)
                .frame(width: 75, alignment: .leading)
                .font(.headline)
            Divider()
            content()
        }
    }
}

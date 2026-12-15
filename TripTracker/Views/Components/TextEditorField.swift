//
//  TextEditorField.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/11/26.
//

import SwiftUI

struct TextEditorField: View {
    @Binding var text: String
    let placehoder: String
    let height: CGFloat?

    var body: some View {
        ZStack(alignment: .topLeading) {
            if $text.wrappedValue.isEmpty {
                Text(placehoder)
                    .frame(width: .infinity, alignment: .leading)
                    .padding(.leading, 12)
                    .padding(.top, 10)
                    .foregroundStyle(.placeholder.opacity(0.5))
            }
            TextEditor(text: $text)
                .padding(.leading, 8)
                .frame(height: height)
        }
    }
}

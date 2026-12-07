//
//  RatingView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 10/25/26.
//

import SwiftUI

/// A simple interactive star rating view.
///
/// `RatingView` displays a horizontal row of tappable stars representing a rating.
/// It supports dynamic updates through a bound integer value and includes accessibility
/// features for VoiceOver users.
///
/// Example:
/// ```swift
/// @State private var rating = 3
///
/// RatingView(rating: $rating)
/// ```
///
/// The view can also be customized by providing different images or colors for
/// the active and inactive states.
struct RatingView: View {
    /// The current rating value, bound to an external state.
    @Binding var rating: Int

    /// Optional text label displayed before the stars.
    var label = ""

    /// The maximum number of stars to display.
    var maximumRating = 10

    /// The image used for unselected (off) stars.
    var offImage: Image?

    /// The image used for selected (on) stars.
    var onImage = Image(systemName: "star.fill")

    /// The color for unselected (off) stars.
    var offColor = Color.gray

    /// The color for selected (on) stars.
    var onColor = Color.yellow

    var body: some View {
        HStack {
            if !label.isEmpty {
                Text(label)
            }

            // Create a button for each possible rating value.
            ForEach(1...maximumRating, id: \.self) { number in
                Button {
                    // Update the rating when the user taps a star.
                    rating = (rating == number) ? 0 : number
                } label: {
                    image(for: number)
                        .foregroundStyle(number > rating ? offColor : onColor)
                }
            }
        }
        .buttonStyle(.plain)  // Removes default button styling to make stars appear inline.

        // Accessibility configuration for VoiceOver users.
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(
            rating == 0
                ? "No rating" : rating == 1 ? "1 star" : "\(rating) stars"
        )
        .accessibilityAdjustableAction { direction in
            // Allow adjusting the rating with swipe gestures.
            switch direction {
            case .increment:
                if rating < maximumRating {
                    rating += 1
                }
            case .decrement:
                if rating > 0 {
                    rating -= 1
                }
            default:
                break
            }
        }
    }

    /// Returns the appropriate image for the given star index.
    ///
    /// If `offImage` is provided, it will be used for unselected stars;
    /// otherwise, the `onImage` will be used for both states.
    ///
    /// - Parameter number: The star position (1-based index).
    /// - Returns: The `Image` to display.
    func image(for number: Int) -> Image {
        if number > rating {
            offImage ?? onImage
        } else {
            onImage
        }
    }
}

#Preview {
    RatingView(rating: .constant(4))
}

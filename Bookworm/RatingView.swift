//
//  RatingView.swift
//  Bookworm
//
//  Created by Арина Петрожицкая on 26.12.25.
//

import SwiftUI

struct RatingView: View {
    @Binding var rating: Int
    
    var label = ""
    var maximumRating = 5
    
    var offImage: Image?
    var onImage = Image(systemName: "star.fill")
    
    var offColor = Color.gray
    var onColor = Color.yellow
    
    var body: some View {
        HStack{
            if label.isEmpty == false {
                Text(label)
            }
            
            ForEach(1..<maximumRating + 1, id: \.self) { number in
                Button{
                    withAnimation(.spring()) {
                        rating = number
                    }
                } label:{
                    image(for: number)
                        .foregroundStyle(number > rating ? offColor : onColor)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(rating == 1 ? "1 Star" : "\(rating) Stars")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                if rating < maximumRating {
                    withAnimation(.spring()) {
                        rating += 1
                    }
                }
            case .decrement:
                if rating > 1 {
                    withAnimation(.spring()) {
                        rating -= 1
                    }
                }
            default:
                break
            }
            
        }
    }
    
    func image(for number: Int) -> Image {
        if number > rating {
            offImage ?? onImage
        } else {
            onImage
        }
    }
}

#Preview {
    RatingView(rating: .constant(2))
}

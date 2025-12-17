//
//  MenuView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var menu: some View {
        VStack {
            ForEach(MainView.deepNames.indices[1...],
                    id: \.self) { index in
                pillButton(imageName: MainView.icons[index],
                           text: getDeepViewName(index),
                           colorGenerator: {getColors(colorScheme: $0)[index]}) {
                    viewNumber = getDeepViewNumber(index)
                    oldViewsLeft = 0
                    newViewsLeft = getDeepViewCount(index) - 1
                }
            }
        }.fixedSize(horizontal: true, vertical: true)
        Spacer(minLength: 15)
    }
}

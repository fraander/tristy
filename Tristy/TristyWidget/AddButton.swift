//
//  AddButton.swift
//  Tristy
//
//  Created by frank on 12/20/26.
//

import SwiftUI
import WidgetKit

struct AddButton: View {
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        Image(systemName: "plus")
            .font(.callout.weight(.semibold))
            .foregroundStyle(renderingMode == .accented ? Color.primary : Color.white)
            .frame(width: 32, height: 32)
            .background(
                Circle()
                    .fill(renderingMode == .accented ? Color.primary.opacity(0.18) : Color.accentColor)
            )
    }
}

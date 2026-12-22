//
//  MenuItemView.swift
//  Occcam News
//
//  Created by Brian Munjoma on 20/12/2023.
//

import SwiftUI

extension MenuItem {
    struct ListView<Navigation: View>: View {
        @Binding var selection: MenuItem.ID?
        let navigation: (MenuItem) -> Navigation

        var body: some View {
            List(selection: $selection) {
                ForEach([MenuItem.search, .saved]) {
                    navigation($0)
                }

                Section {
                    ForEach(MenuItem.newsCategoryItems) {
                        navigation($0)
                    }
                } header: {
                    Text("Categories")
                }
                .navigationTitle("Occam News")
            }
            .listStyle(.sidebar)
        }
    }
}

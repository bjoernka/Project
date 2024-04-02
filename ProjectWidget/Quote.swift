//
//  Quote.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 31/3/2024.
//

import Foundation

struct Quote: Decodable, Identifiable {
    var id: String { quote }
    let quote: String
    let author: String

    static let allQuotes = Bundle.main.decode([Quote].self, from: "Quotes.json")
    static let example = allQuotes[0]
}

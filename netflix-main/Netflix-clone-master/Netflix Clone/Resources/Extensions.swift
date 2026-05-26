//
//  Extensions.swift
//  Netflix Clone
//
//  Created by Mac OS 13 on 19/05/2026.
//

import Foundation


extension String {
    func capitalizeFirstLetter() -> String {
        return self.prefix(1).uppercased() + self.lowercased().dropFirst()
    }
}

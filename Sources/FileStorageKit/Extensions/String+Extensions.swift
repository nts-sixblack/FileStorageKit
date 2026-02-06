//
//  String+Extensions.swift
//  FileStorageKit
//
//  Created by Thanh Sau on 16/3/25.
//

import Foundation

extension String {
  public var symbol: Character {
    guard let c = first, c.isLetter else {
      return Character("#")
    }
    return c.convertToUpperCase()
  }

  public var withWhitespace: String {
    isEmpty ? "" : "\(self) "
  }

  public func convertToValidFileName() -> String {
    components(separatedBy: .init(charactersIn: "/:?%*|\"<>")).joined(separator: "_")
  }
}

extension Character {
  func convertToUpperCase() -> Character {
    if isUppercase {
      return self
    }
    return Character(uppercased())
  }
}

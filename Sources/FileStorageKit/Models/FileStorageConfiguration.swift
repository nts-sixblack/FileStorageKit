//
//  FileStorageConfiguration.swift
//  FileStorageKit
//
//  Created by Thanh Sau on 18/3/25.
//

import Foundation

public struct FileStorageConfiguration {
  /// The root URL for file operations. Defaults to the App's Document Directory.
  public let rootURL: URL

  /// Strategy for naming files when duplicates exist.
  public let namingStrategy: NamingStrategy

  public init(rootURL: URL = URL.documentUrl, namingStrategy: NamingStrategy = .increment) {
    self.rootURL = rootURL
    self.namingStrategy = namingStrategy
  }
}

public enum NamingStrategy {
  /// Appends an incrementing number in parentheses, e.g., "file_(1).txt"
  case increment
  /// Appends a timestamp, e.g., "file_20230101120000.txt"
  case timestamp
  /// Overwrites existing files (Not recommended for safe storage)
  // case overwrite // Implemented by logic in manager if needed, usually we want safe creation.

  /// Custom naming strategy closure
  case custom((String, Int) -> String)
}

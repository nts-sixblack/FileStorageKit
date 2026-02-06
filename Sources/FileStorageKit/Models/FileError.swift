//
//  FileError.swift
//  FileStorageKit
//
//  Created by Thanh Sau on 17/3/25.
//

import Foundation

public enum FileError: Error, LocalizedError {
  case securityScopeAccessFailed
  case notDirectory
  case itemNotFound
  case fileModelCreationFailed(url: URL)
  case unowned(error: Error)

  public var errorDescription: String? {
    switch self {
    case .itemNotFound:
      "Item not found"
    case .securityScopeAccessFailed:
      "Failed to access security scoped resource"
    case .notDirectory:
      "Parent is not a directory"
    case .fileModelCreationFailed(let url):
      "Failed to create File at URL: \(url.absoluteString)"
    case .unowned(let error):
      "File error: \(error.localizedDescription)"
    }
  }
}

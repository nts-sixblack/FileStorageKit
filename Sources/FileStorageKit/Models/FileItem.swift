//
//  FileItem.swift
//  FileStorageKit
//
//  Created by Thanh Sau on 16/3/25.
//

import Combine
import Foundation
import UniformTypeIdentifiers

public struct FileItem: Hashable, Codable {
  public var id: UUID = .init()
  public var name: String
  public var isDirectory: Bool
  public var createTime: Double
  public var url: URL
  public var children: [FileItem]
  public var selected: Bool

  public var countFile: Int { children.count { !$0.isDirectory } }
  public var selectedFiles: [FileItem] { children.filter { !$0.isDirectory && $0.selected } }
  public var selectedFolder: [FileItem] { children.filter { $0.isDirectory && $0.selected } }

  /// Short path relative to a root directory (defaults to Documents)
  public func path(relativeTo root: URL = URL.documentUrl) -> String {
    let rootPath = root.path
    let fullPath = url.path
    if fullPath.hasPrefix(rootPath) {
      let relativePath = String(fullPath.dropFirst(rootPath.count))
      return relativePath.hasPrefix("/") ? String(relativePath.dropFirst()) : relativePath
    }
    return name
  }

  @available(*, deprecated, message: "Use path(relativeTo:) instead")
  public var shortPath: String {
    path(relativeTo: URL.documentUrl)
  }

  public init(
    name: String,
    isDirectory: Bool,
    createTime: Double,
    lastModified _: Double,
    url: URL,
    children: [FileItem],
    selected: Bool
  ) {
    self.name = name
    self.isDirectory = isDirectory
    self.createTime = createTime
    self.url = url
    self.children = children
    self.selected = selected
  }

  // Init from folder name (relative to root directory)
  public init?(from folder: String, relativeTo root: URL = URL.documentUrl) {
    let url = root.appendingPathComponent(folder, isDirectory: true)
    self.init(from: url)
  }

  // Init from URL
  public init?(from url: URL) {
    self.url = url
    name = url.lastPathComponent
    let manager = FileManager.default

    if url.isExists {
      isDirectory = url.isDirectory
      if let att = try? manager.attributesOfItem(atPath: url.path),
        let date = att[FileAttributeKey.creationDate] as? NSDate
      {
        createTime = date.timeIntervalSince1970
      } else {
        createTime = Date().timeIntervalSince1970
      }
      selected = false
      if isDirectory {
        if let items = try? manager.contentsOfDirectory(
          at: url,
          includingPropertiesForKeys: nil,
          options: .skipsSubdirectoryDescendants
        ) {
          children = items.compactMap { FileItem(from: $0) }.sorted(by: >)
        } else {
          children = []
        }
      } else {
        children = []
      }
    } else {
      do {
        try manager.createDirectory(at: url, withIntermediateDirectories: true)
        isDirectory = true
        createTime = Date().timeIntervalSince1970
        children = []
        selected = false
      } catch {
        return nil
      }
    }
  }

  // Init from path (relative to root directory)
  public init?(path: String, relativeTo root: URL = URL.documentUrl) {
    let fullURL = root.appendingPathComponent(path)
    self.init(from: fullURL)
  }

  @available(*, deprecated, renamed: "init(path:relativeTo:)")
  public init?(fromShortPath shortPath: String) {
    self.init(path: shortPath)
  }

  /// Create FileItem from path (relative to root directory)
  public static func create(from path: String, relativeTo root: URL = URL.documentUrl) -> FileItem?
  {
    let fullURL = root.appendingPathComponent(path)
    return FileItem(from: fullURL)
  }

  /// Create file from path with content
  public static func createFile(
    path: String, relativeTo root: URL = URL.documentUrl, content: Data? = nil
  ) -> FileItem? {
    let fullURL = root.appendingPathComponent(path)
    let manager = FileManager.default

    // Create parent directories if they don't exist
    let parentURL = fullURL.deletingLastPathComponent()
    if !parentURL.isExists {
      do {
        try manager.createDirectory(at: parentURL, withIntermediateDirectories: true)
      } catch {
        print("Failed to create parent directory: \(error)")
        return nil
      }
    }

    // Create the file if it doesn't exist
    if !fullURL.isExists {
      do {
        if let content {
          try content.write(to: fullURL)
        } else {
          try Data().write(to: fullURL)
        }
      } catch {
        print("Failed to create file: \(error)")
        return nil
      }
    }

    return FileItem(from: fullURL)
  }

  /// Create file from path with string content
  public static func createFile(
    path: String, relativeTo root: URL = URL.documentUrl, content: String,
    encoding: String.Encoding = .utf8
  ) -> FileItem? {
    guard let data = content.data(using: encoding) else {
      print("Failed to convert string to data with encoding: \(encoding)")
      return nil
    }
    return createFile(path: path, relativeTo: root, content: data)
  }
}

extension FileItem: Comparable {
  public static func < (lhs: FileItem, rhs: FileItem) -> Bool { lhs.createTime < rhs.createTime }

  public static func <= (lhs: FileItem, rhs: FileItem) -> Bool { lhs.createTime <= rhs.createTime }

  public static func >= (lhs: FileItem, rhs: FileItem) -> Bool { lhs.createTime >= rhs.createTime }

  public static func > (lhs: FileItem, rhs: FileItem) -> Bool { lhs.createTime > rhs.createTime }

  public static func == (lhs: FileItem, rhs: FileItem) -> Bool { lhs.createTime == rhs.createTime }
}

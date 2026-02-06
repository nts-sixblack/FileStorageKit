# FileStorageKit

`FileStorageKit` is a Swift Package Manager (SPM) library designed to simplify file management in iOS and macOS applications. It provides a clean, reactive API based on `Combine` for creating, moving, renaming, and deleting files and folders, along with helper extensions for `URL` and `String`.

## Features

- 📂 **Easy Folder & File Management**: Create, move, rename, delete files and folders.
- ⚡️ **Combine Support**: All operations return `AnyPublisher` for easy integration with reactive pipelines.
- 🛠 **Extensions**: Useful `URL` and `String` extensions for file path manipulation.
- 📱 **Cross Platform**: Supports iOS 15+ and macOS 12+.

## Installation

### Swift Package Manager

In Xcode, go to **File > Add Package Dependencies...** and enter the URL of this repository:

```
https://github.com/nts-sixblack/FileStorageKit.git
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/nts-sixblack/FileStorageKit.git", from: "1.0.0")
]
```

## Usage

### 1. Initialize Manager

You can initialize `FileStorageManager` with a default configuration or customize it.

```swift
import FileStorageKit
import Combine

// Default configuration (documents directory, incrementing strategy)
let fileManager = FileStorageManager()

// Custom configuration
let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.myapp")!
let config = FileStorageConfiguration(
    rootURL: appGroupURL,
    namingStrategy: .timestamp // or .increment, .custom
)
let customManager = FileStorageManager(config: config)

var cancellables = Set<AnyCancellable>()
```

### 2. Create a Folder

```swift
// Assuming you have a parent folder item
let rootFolder = FileItem(from: "MyDocuments")! // Initialized relative to Documents directory

fileManager.createFolder(name: "New Folder", in: rootFolder)
    .sink(receiveCompletion: { completion in
        if case .failure(let error) = completion {
            print("Error: \(error)")
        }
    }, receiveValue: { newFolder in
        print("Created folder: \(newFolder.name) at \(newFolder.url)")
    })
    .store(in: &cancellables)
```

### 3. Create a File

```swift
import UniformTypeIdentifiers

let data = "Hello, World!".data(using: .utf8)!

fileManager.createFile(
    name: "hello.txt",
    from: data,
    type: .plainText,
    in: rootFolder
)
.sink { completion in
   // Handle completion
} receiveValue: { newFile in
   print("Created file: \(newFile.name)")
}
.store(in: &cancellables)
```

### 4. Move Files

```swift
fileManager.moveFile(from: fileItem, to: destinationFolder)
    .sink { _ in } receiveValue: { movedFile in
        print("Moved to: \(movedFile.url)")
    }
    .store(in: &cancellables)
```

## Configuration

### FileStorageConfiguration
You can configure the manager using `FileStorageConfiguration`:
- **rootURL**: The base URL for operations (default: `URL.documentUrl`). Useful for App Groups.
- **namingStrategy**: Strategy for handling duplicate file names.
    - `.increment`: `file_(1).txt` (default)
    - `.timestamp`: `file_20231027120000_1.txt`
    - `.custom`: Define your own closure `(String, Int) -> String`.

### FileItem Initialization
`FileItem` now supports initialization relative to a specific root URL, making it flexible for different storage locations.

```swift
let item = FileItem(path: "SubFolder/file.txt", relativeTo: customRootURL)
```

## Models

### FileItem

Represents a file or folder.

- `name`: Name of the file/folder.
- `isDirectory`: Boolean indicating if it's a directory.
- `url`: absolute URL.
- `children`: Array of `FileItem` (if it's a directory).
- `createTime`: Creation timestamp.

### FileError

Enum representing possible errors:

- `.notDirectory`: Operation requires a directory.
- `.itemNotFound`: File/Folder not found.
- `.securityScopeAccessFailed`: Failed to access security scoped resource.
- `.fileModelCreationFailed`: Failed to create `FileItem` model after operation.

## License

This library is available under the MIT license.

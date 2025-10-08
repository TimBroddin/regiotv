# RegioTV - Agent Guidelines

## Build Commands
- Build: `xcodebuild -scheme RegioTV -configuration Debug build`
- Clean: `xcodebuild -scheme RegioTV clean`
- Archive: `xcodebuild -scheme RegioTV archive`

## Test Commands
- Run tests: `xcodebuild -scheme RegioTV test` (no tests currently configured)
- Test single target: Use Xcode IDE for individual test execution

## Code Style Guidelines

### Imports
- Import Foundation first, then SwiftUI, then SwiftData
- Group system imports before third-party imports

### Formatting
- Use 4-space indentation (no tabs)
- Place opening braces on same line
- Use trailing closures for single closure parameters

### Types & Naming
- Use PascalCase for types, structs, classes: `ContentView`, `RegioTVApp`
- Use camelCase for variables, functions: `modelContext`, `addItem()`
- Use descriptive names: `sharedModelContainer` not `container`

### SwiftUI Patterns
- Use `@Environment(\.modelContext)` for SwiftData access
- Use `@Query` for data fetching
- Wrap mutations in `withAnimation` blocks
- Use `#Preview` for SwiftUI previews with `.modelContainer(for: Item.self, inMemory: true)`

### Error Handling
- Use `fatalError()` for unrecoverable errors during initialization
- Handle SwiftData errors gracefully in UI operations
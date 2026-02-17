# Sui Unity SDK - Build System

This directory contains build scripts for the Sui Unity SDK project. The build system supports headless builds for multiple platforms using Unity's command-line interface.

## Quick Start

### Unix/Linux/macOS
```bash
chmod +x build.sh
./build.sh webgl
```

### Windows
```batch
build.bat webgl
```

## Build Targets

| Target | Platform | Best For |
|--------|----------|----------|
| `webgl` | Web Browser (WebGL 2.0) | Testing in browser, web deployment |
| `windows` | Windows 64-bit | Standalone Windows executable |
| `macos` | macOS Universal | Standalone macOS application |
| `linux` | Linux 64-bit | Standalone Linux executable |
| `android` | Android | Mobile Android app |
| `ios` | iOS | Mobile iOS app |
| `all` | All platforms | Build everything (long process) |

## Usage Examples

### Basic Builds

**WebGL (simplest, recommended for testing)**
```bash
./build.sh webgl
```

**Windows Standalone**
```bash
./build.sh windows
```

**Development Build (with debug symbols)**
```bash
./build.sh webgl -d
./build.sh windows --dev
```

### Advanced Usage

**Using Unity directly**
```bash
unity -projectPath . \
  -buildTarget WebGL \
  -executeMethod BuildScript.BuildWebGL \
  -quit -batchmode -nographics
```

**For development/debug builds**
```bash
export DEVELOPMENT_BUILD=1
unity -projectPath . \
  -buildTarget WebGL \
  -executeMethod BuildScript.BuildWebGL \
  -quit -batchmode -nographics
```

**Multiple builds (one at a time)**
```bash
./build.sh windows
./build.sh macos
./build.sh linux
```

## Build Configuration

### C# Build Script
**Location:** `Assets/Editor/BuildScript.cs`

Key features:
- Automatic scene discovery from `Assets/SuiUnitySDK/Samples/Scenes`
- Build logging to `Build/build_log.txt`
- Support for development builds (with `-d` flag)
- Clear error reporting and exit codes
- Build statistics (size, time, output location)

### Build Methods

The BuildScript provides these methods callable via `-executeMethod`:

- `BuildScript.BuildWebGL` - WebGL build
- `BuildScript.BuildWindows` - Windows 64-bit build
- `BuildScript.BuildMac` - macOS build
- `BuildScript.BuildLinux` - Linux build
- `BuildScript.BuildAndroid` - Android build
- `BuildScript.BuildiOS` - iOS build
- `BuildScript.PrintHelp` - Show help information

## Build Output

All builds are created in the `Build/` directory:

```
Build/
├── WebGL/           # WebGL build output
├── Windows/         # Windows executable
├── macOS/           # macOS app bundle
├── Linux/           # Linux executable
├── Android/         # Android APK/AAB
├── iOS/             # iOS Xcode project
└── build_log.txt    # Build log with timestamps
```

## System Requirements

- **Unity:** 2022.3.16f1 LTS or later
- **Platform SDKs:** 
  - Windows: Visual Studio or Build Tools
  - macOS: Xcode
  - Linux: Build Tools
  - Android: Android SDK/NDK
  - iOS: Xcode

- **Disk Space:** Min 10 GB for full builds
- **Time:** Varies by platform and machine (5-30 minutes per build)

## Scenes

The build system automatically includes all scenes found in:
```
Assets/SuiUnitySDK/Samples/Scenes/
```

To include additional scenes:
1. Add them to the project
2. Ensure they're in the Build Settings (File > Build Settings)
3. The script will automatically discover them

## Troubleshooting

### Unity not found
```
Error: Unity not found in PATH
```
**Solution:** Install Unity 2022.3.16f1+ or add its path to your PATH environment variable.

### Build fails with script errors
1. Check `Build/build_log.txt` for details
2. Ensure all assets are properly imported
3. Fix any compilation errors in the project

### WebGL build requires specific settings
The script automatically handles WebGL configuration. Ensure:
- WebGL templates are present (they are)
- Supported formats are enabled in Player Settings

### Out of disk space
WebGL builds are smallest (~50-150 MB), try building WebGL first to verify setup.

## Development Workflow

### During Development
1. Open the project in Unity Editor
2. Make changes and test in Editor
3. Use `./build.sh webgl` for quick web builds
4. Use `./build.sh windows` for testing on desktop

### Before Release
```bash
./build.sh all
# Or build specific targets:
./build.sh webgl
./build.sh windows
./build.sh linux
```

## CI/CD Integration

### GitHub Actions Example
```yaml
- name: Build WebGL
  run: ./build.sh webgl

- name: Build Windows
  run: ./build.sh windows
```

### Environment Variables
- `DEVELOPMENT_BUILD=1` - Builds with debug symbols
- `CI=true` - Can be used for CI-specific logic

## Advanced: Custom Build Scripts

To create custom build methods, add to `BuildScript.cs`:

```csharp
public static void CustomBuild()
{
    BuildTarget(BuildTarget.StandaloneWindows64, "Custom", "Build/Custom/output.exe");
}
```

Then call:
```bash
unity -projectPath . -buildTarget StandaloneWindows64 -executeMethod BuildScript.CustomBuild
```

## Debugging Build Issues

### View full build output
```bash
./build.sh webgl 2>&1 | tee build_output.txt
```

### Run build in Editor mode (non-headless)
```bash
unity -projectPath . -buildTarget WebGL
# Then use File > Build & Run in the editor
```

### Check build log
```bash
cat Build/build_log.txt
tail -f Build/build_log.txt  # Watch in real-time
```

## Support

For issues with:
- **Build Script:** Check `Assets/Editor/BuildScript.cs`
- **Project Setup:** Refer to main `README.md`
- **Sui Integration:** See `Assets/SuiUnitySDK/` documentation

## License

Part of the Sui Unity SDK - see LICENSE file in project root.

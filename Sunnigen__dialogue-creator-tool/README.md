# Fire Emblem Dialogue Creator Tool

A standalone tool for creating and editing Fire Emblem-style tactical RPG dialogues using Godot 4.3.

## Features

- ✅ **Visual Dialogue Editor** - Create dialogues with an intuitive GUI
- ✅ **Multi-Portrait Support** - Multiple characters in conversations
- ✅ **Real-time Preview** - See JSON output as you edit
- ✅ **Test Integration** - Test dialogues directly in the editor
- ✅ **Backwards Compatibility** - Supports both old and new dialogue formats
- ✅ **Character Mapping** - Smart conversion between character IDs and portrait files

## Quick Start

### Prerequisites
- Godot 4.3 or later
- Git with submodule support

### Installation

1. **Clone with submodules:**
   ```bash
   git clone --recursive https://github.com/Sunnigen/dialogue-creator-tool.git
   cd dialogue-creator-tool
   ```

2. **If already cloned, initialize submodules:**
   ```bash
   git submodule update --init --recursive
   ```

3. **Open in Godot:**
   - Open Godot 4.3+
   - Import the project by selecting `project.godot`
   - The tool will launch automatically

## Project Structure

```
dialogue-creator-tool/
├── dialogue_creator/          # Main tool interface
│   ├── DialogueCreator.gd     # Main controller
│   ├── DialogueCreator.tscn   # UI scene
│   └── components/            # UI components
├── game_core/                 # Submodule → Fire Emblem game repo
│   ├── dialogue/              # Core dialogue system
│   ├── globals/               # Shared managers (DialogueManager, etc.)
│   ├── data/dialogue/         # Sample dialogue files
│   └── assets/portraits/      # Character portrait assets
├── project.godot              # Standalone Godot project
└── README.md
```

## Usage

### Creating New Dialogues

1. **Launch the tool** - Run the project in Godot
2. **Add sequences** - Click "Add Sequence" to create dialogue lines
3. **Configure speakers** - Set speaker names and text
4. **Add portraits** - Use "Add Portrait" to add character visuals
5. **Test dialogue** - Click "Test Dialogue" to preview in-engine
6. **Export** - Save as JSON files for use in your game

### Loading Existing Dialogues

1. **Click "Load"** - Opens file dialog to game dialogue directory
2. **Select dialogue file** - Choose from existing JSON files
3. **Multi-dialogue support** - If file contains multiple dialogues, select which to edit
4. **Edit and save** - Modify and save back to the game

### Character Portraits

The tool automatically scans portrait assets and provides character selection. Character mapping handles conversion between:
- **Dialogue IDs** (e.g., "village_elder") ↔ **Portrait files** (e.g., "villager old man.png")

## Development

### Updating Game Core

When the main game repository updates:

```bash
cd game_core
git pull origin main
cd ..
git add game_core
git commit -m "Update game core to latest version"
git push
```

### Adding New Features

The dialogue creator is designed to be extended. Key areas:
- **Components** - Add new UI elements in `dialogue_creator/components/`
- **Character mapping** - Update mappings in `SequencePanel.gd`
- **Export formats** - Modify export logic in `DialogueCreator.gd`

## Dependencies

This tool depends on the main Fire Emblem game repository as a Git submodule:
- **Repository**: [ferl](https://github.com/Sunnigen/ferl)
- **Components used**:
  - `DialogueManager.gd` - Core dialogue system
  - `DialogueOverlay.gd` - Dialogue display
  - Portrait system - Character rendering
  - Sample dialogue data - Test files

## Contributing

1. Fork this repository
2. Create a feature branch
3. Make your changes
4. Test with the dialogue creator
5. Submit a pull request

## License

This project follows the same license as the main Fire Emblem game repository.

## Troubleshooting

### Common Issues

**"Failed to load character portraits"**
- Ensure submodules are initialized: `git submodule update --init --recursive`
- Check that `game_core/assets/portraits/talking_frames/` contains PNG files

**"DialogueManager not found"**
- Verify autoloads in `project.godot` point to correct submodule paths
- Ensure the main game repository is properly included as submodule

**"Cannot save dialogue files"**
- Check write permissions to `game_core/data/dialogue/` directory
- Ensure the game core submodule is not in a detached HEAD state

### Getting Help

- Check the [main game repository](https://github.com/Sunnigen/ferl) documentation
- Review dialogue format specifications in `game_core/docs/`
- Open an issue on this repository for tool-specific problems
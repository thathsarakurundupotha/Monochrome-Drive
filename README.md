# Monochrome Drive

> **One philosophy. Every interface. No exceptions.**

https://github.com/user-attachments/assets/ea636198-2afc-4a6b-a11b-a499130f5b8f

Monochrome isn't just a colour scheme. It's a philosophy.

Monochrome Drive is a personal collection of configurations, themes, customisations, and tools built around one simple idea: **monochrome in anything.**

From desktop environments and terminal emulators to file managers and everything in between, this project aims to create a consistent, minimal, and distraction-free digital experience.

---

## Quick Start / Demo

Monochrome Drive currently includes configurations for:

| Application | Description |
|---|---|
| **Quickshell** | A minimal desktop shell with custom components and system controls. |
| **Kitty** | A clean, monochrome terminal experience. |
| **Yazi** | A minimal file manager theme with consistent colours and styling. |
| **Hyprland** | A tiling window manager with the Monochrome Drive aesthetic + Quickshell integration. |
| **Neovim/LazyVim** | A customised LazyVim-based editing environment featuring a custom monochrome colorscheme and consistent plugin styling. |
| **Obsidian** | A monochromatic knowledge-management workspace designed for clean note-taking and organised thinking. |
| **OBS Studio** | A clean, monochrome production interface for recording and streaming. |

The project is continuously evolving, with more applications and configurations planned.

## Table of Contents

- [Installation](#installation)
- [Usage](#usage)
- [Development](#development)
- [Contribute](#contribute)
- [License](#license)

## Installation

### Prerequisites

The current configurations are primarily intended for Linux environments.

Depending on which configuration you want to use, you may need:

- [Quickshell](https://quickshell.org/)
    - [Calcure](https://github.com/anufrievroman/calcure) — calendar and task views
    - [Cava](https://github.com/karlstav/cava) — audio visualizer
    - [Kotofetch](https://github.com/hxpe-dev/kotofetch) - Japanese quotes
- [Kitty](https://sw.kovidgoyal.net/kitty/)
- [Yazi](https://yazi-rs.github.io/)
- [Hyprland](https://hypr.land/)
- [Neovim/LazyVim](https://www.lazyvim.org/)
- [Obsidian](https://obsidian.md/)
- [OBS Studio](https://obsproject.com/)

Make sure the relevant application is installed before applying its configuration.

### Getting the repository

Clone the repository:

```bash
git clone https://github.com/thathsarakurundupotha/Monochrome-Drive
cd Monochrome-Drive
```

### Applying configurations

Configuration files should be placed in their respective application directories.

| Application | Configuration directory |
|---|---|
| Quickshell | `~/.config/quickshell/` |
| Kitty | `~/.config/kitty/` |
| Yazi | `~/.config/yazi/` |
| Hyprland | `~/.config/hypr/` |
| Neovim/LazyVim | Go to [monochrome.nvim](https://github.com/thathsarakurundupotha/monochrome.nvim) |
| Obsidian | `~/Documents/Obsidian Vault/.obsidian/themes/` |
| OBS Studio | `~/.config/obs-studio/themes` |

Back up your existing configurations before replacing or merging files.

Refer to each application's documentation for additional dependencies and configuration requirements.

## Usage

Monochrome Drive is designed to be modular. You don't need to use every configuration to enjoy the aesthetic.

Choose the components you want and apply them independently.

### Quickshell

A custom desktop shell focused on minimalism, functionality, and consistency.

(Inspiration from [Akira_YASB by MrDLingters](https://github.com/MrDLingters/Akira_YASB))

<p align="center">
  <img src="screenshots/quickshell.png">
</p>

Current features include:

- Minimal monochrome bar.
- Application launcher.
- Audio manager.
- Bluetooth manager.
- Network manager.
- Notification server and manager.
- Custom system interactions through IPC.

### Kitty

A monochrome terminal configuration designed to provide a clean and consistent command-line experience.

https://github.com/user-attachments/assets/544c031d-0b39-4424-acf4-c6cf4f1eb755

The emphasis is on:

- Minimal visual clutter.
- Consistent typography.
- Subtle contrast.
- A cohesive terminal appearance.

### Yazi

<p align="center">
  <img src="screenshots/yazi.png">
</p>

A monochrome file manager configuration that extends the same visual identity into file navigation.

The theme focuses on:

- Consistent foreground and background colours.
- Minimal interface styling.
- Unified icon and text presentation.
- Clear visual hierarchy.

### Hyprland

A customised Hyprland configuration designed to complement the Monochrome Drive aesthetic.

The configuration focuses on a minimal window-management experience, subtle visual effects, and seamless integration with the rest of the desktop environment.

**Features:**
- Minimal window decorations and consistent border styling.
- Custom gaps and window layouts.
- Carefully configured animations and transitions.
- Application-specific window rules.
- Custom keybindings and workspace management.
- Integration with Quickshell and other desktop utilities.
- Automated startup of essential applications and services.

The goal is to maintain a clean and cohesive desktop experience while keeping window management practical and efficient.

### Neovim

<p align="center">
  <img src="screenshots/monochrome.png">
</p>

A minimalist, monochromatic Neovim configuration built around consistency, simplicity, and functionality.

Featuring a custom **Monochrome.nvim** colorscheme, the configuration extends the monochromatic aesthetic throughout the editing environment, including syntax highlighting, LSP, completion, and plugin interfaces.

Built on LazyVim, with a modular setup designed to keep the editor clean, practical, and distraction-free.

**Highlights:**
- Custom Monochrome.nvim colorscheme.
- Blink.cmp completion.
- Treesitter syntax highlighting.
- LSP integration.
- Modular plugin configuration.
- Consistent monochromatic UI across supported plugins.

### Obsidian

<p align="center">
  <img src="screenshots/obsidian.png">
</p>

A minimalist, monochromatic workspace for organising thoughts, managing knowledge, and connecting ideas.

Customised with a consistent grayscale palette, the Obsidian setup brings the Monochrome aesthetic into the note-taking and knowledge-management experience without compromising readability or usability.

**Highlights:**
- Consistent monochrome visual styling.
- Minimalist interface with reduced visual clutter.
- Unified typography and colour treatment.
- Clean, distraction-free writing environment.
- A cohesive appearance across the workspace.

Designed to make organising and exploring ideas feel as clean as the rest of the desktop.

### OBS Studio

<p align="center">
  <img src="screenshots/obs-studio.png">
</p>

A monochromatic OBS Studio setup focused on a clean, consistent, and distraction-free production environment.

The interface is styled to complement the rest of Monochrome Drive, bringing a restrained grayscale aesthetic to recording and streaming workflows.

**Highlights:**
- Monochrome interface styling.
- Consistent grayscale colour palette.
- Minimalist visual presentation.
- Reduced visual distractions.
- Cohesive appearance across the production workspace.

Keeping the tools for recording and streaming aligned with the same visual philosophy.

## Development

Monochrome Drive is an ongoing personal project.

Configurations are developed, tested, and refined individually before being incorporated into the wider collection.

### Design principles

Every addition should follow a few core principles:

1. **Monochromatic consistency** — Maintain a unified visual language.
2. **Minimal interfaces** — Avoid unnecessary decorations and visual noise.
3. **Practical functionality** — Aesthetic improvements should never compromise usability.
4. **Modularity** — Keep configurations organised and reusable.
5. **Continuous refinement** — Improve existing components as the project evolves.

### Project structure

The repository is organised by application so that each configuration can be maintained independently.

```text
Monochrome-Drive/
│
├── quickshell/
│   └── ...
│
├── kitty/
│   └── ...
│
├── yazi/
│   └── ...
│
├── hypr/
│   └── ...
│
├── README.md
└── LICENSE
```

Additional applications and components may be introduced as the project grows.

## Contribute

Monochrome Drive is primarily a personal project, but ideas, improvements, and contributions are welcome.

If you have an idea that fits the monochrome philosophy, feel free to contribute.

Some ways to contribute:

- Suggest configurations for additional applications.
- Improve existing themes and configurations.
- Report bugs or compatibility issues.
- Suggest usability improvements.
- Share ideas for maintaining a consistent monochrome aesthetic.

When contributing, try to preserve the project's central principles: simplicity, consistency, functionality, and minimalism.

## License

Monochrome Drive is licensed under the GNU General Public License v3.0 (GPL-3.0).

You are free to use, study, modify, and redistribute the contents of this repository under the terms of the license.

Any distributed modified versions or derivative works must comply with the conditions of the GNU GPL v3.

See the LICENSE file for the complete license text.

For more information, visit the GNU GPL v3 official page.

---

<p align="center">

**MONOCHROME DRIVE**

*If it can be customised, it can be monochromed.*

</p>

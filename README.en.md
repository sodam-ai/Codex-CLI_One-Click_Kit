# Codex CLI One-Click Kit

> A Windows helper with a Korean menu that lets people who are new to computers and AI install, run, update, diagnose and remove OpenAI's **Codex CLI** (an AI coding tool that works inside a folder when you ask it in plain words) by **double-clicking one file**.

> ⚠️ **This is an unofficial tool.** SoDam AI Studio built it independently. It is not affiliated with, endorsed by or sponsored by OpenAI. OpenAI, Codex and ChatGPT are trademarks of OpenAI.

**Languages:** [한국어 (default)](./README.md) · English
**Other documents:** [Beginner guide](./Beginner_Guide_EN.md) · [Troubleshooting and commands cheat sheet (Korean)](./오류대처_명령어_치트시트.md) · [License](./LICENSE)

---

## Contents

1. [About the project](#1-about-the-project)
2. [Main features](#2-main-features)
3. [Requirements](#3-requirements)
4. [Download](#4-download)
5. [Installation](#5-installation)
6. [Quick start](#6-quick-start)
7. [Running the kit](#7-running-the-kit)
8. [Settings](#8-settings)
9. [Usage](#9-usage)
10. [How it works](#10-how-it-works)
11. [Commands](#11-commands)
12. [Test, build and deploy (developers and maintainers)](#12-test-build-and-deploy-developers-and-maintainers)
13. [Update summary](#13-update-summary)
14. [Files and documents](#14-files-and-documents)
15. [Workflow](#15-workflow)
16. [Architecture](#16-architecture)
17. [Security and data flow](#17-security-and-data-flow)
18. [Troubleshooting](#18-troubleshooting)
19. [Frequently asked questions](#19-frequently-asked-questions)
20. [Removal](#20-removal)
21. [Legal, copyright, license and commercial use](#21-legal-copyright-license-and-commercial-use)
22. [Disclaimer](#22-disclaimer)

---

## 1. About the project

| Term | Plain explanation |
|---|---|
| **Codex CLI** | An AI tool made by OpenAI. Type "explain this code" into a black window and it answers or creates files. |
| **CLI** | A program you use by typing instead of clicking. |
| **Black window (terminal)** | The window where you type. |
| **One-click kit** | This project: a Korean menu that makes Codex CLI easy to use. |
| **`.bat` file** | A Windows command file that runs when you double-click it. |

The kit **does not contain** the Codex CLI program. When needed, it downloads `@openai/codex` from the public package registry (npm) and installs it.

## 2. Main features

- **Start at once:** press `Enter` in the menu to open Codex.
- **Install, update, remove:** pick a number and the kit runs the command for you.
- **Two modes:** "edit files" and "read only". Your choice is remembered.
- **Folder picker:** Desktop, Documents, Downloads, a new folder, or a pasted path. The last folder is remembered.
- **Personal-folder warning:** the kit asks once more before starting in edit mode somewhere important, such as the Desktop.
- **Self-diagnosis:** checks 9 items and saves them to `진단결과.txt`.
- **Failures are reported as failures:** when install, update, removal or logout fails, you see `[X]`.
- **Safety guard:** fake `codex`, `node` or `npm` programs placed in the working folder are not executed.

## 3. Requirements

### Operating system and computer

| Item | Details |
|---|---|
| Supported system | **Windows only.** This `.bat` file does not run on macOS or Linux. |
| Recommended version | OpenAI recommends **Windows 11**. Windows 10 is supported on a limited basis when fully updated. ([Codex on Windows](https://developers.openai.com/codex/windows)) |
| Tested on | Windows 11, Windows PowerShell 5.1 |
| Hardware (memory, disk) | No minimum was found in the official documentation. |
| Menu language | The kit menu is **Korean only**. |
| Administrator rights | Not needed to run the kit. Installing Node.js or setting up the Codex Windows sandbox may show a permission prompt. |

### Required

| Item | Why | Where to get it |
|---|---|---|
| A Windows PC and internet | Install, sign-in and AI answers need the internet. | |
| **Node.js** (free) | Needed to install and run Codex. The Codex npm package states version 16 or newer; for a fresh install choose an **LTS** (long-term support) version. `npm` comes with it. | <https://nodejs.org/en/download> |
| **ChatGPT account** or **OpenAI API key** | You need one of them to use the AI. | <https://chatgpt.com/> |

### Optional

| Item | What it gives you |
|---|---|
| **winget** (Windows Package Manager) | The kit can offer to install Node.js for you. Without it, install Node.js yourself. ([About winget](https://learn.microsoft.com/windows/package-manager/winget/)) |
| **Git** | Only developers who clone the repository need it. |

### Cost

| What | Cost |
|---|---|
| This kit | Free |
| Node.js | Free |
| Codex with a ChatGPT account | OpenAI's pricing page says Codex is **included in the Free plan** with small limits. Go, Plus, Pro, Business, Edu and Enterprise have different limits. |
| Codex with an API key | Billed separately at OpenAI API rates for what you use. |

Prices and limits change often. Check [OpenAI's Codex pricing](https://developers.openai.com/codex/pricing).

## 4. Download

### Everyone

1. Open the **latest release** page.
   <https://github.com/sodam-ai/Codex-CLI_One-Click_Kit/releases/latest>
2. Under **Assets**, click `Codex-CLI_One-Click_Kit-v3.5.zip` to download it.
3. Right-click the ZIP → **Properties**. If there is an **"Unblock"** box at the bottom, tick it and press OK.
4. Right-click again → **Extract All**.
5. You should see `Codex-CLI_One-Click_Kit.bat` inside the extracted folder.

> ⚠️ **Use the ZIP.** Saving only the `.bat` file from the GitHub page changes its line endings and it may not run correctly.
> ⚠️ **`v1.0` in the release list is an old version.** Do not download it.

### Developers

```powershell
git clone https://github.com/sodam-ai/Codex-CLI_One-Click_Kit.git
```

## 5. Installation

There are two kinds of "installation". The kit itself **needs none**; it helps you install Codex CLI.

| Step | What to do | What you should see |
|---|---|---|
| 1 | Put the extracted folder wherever you like. | The `.bat` file is in the folder. |
| 2 | Double-click `Codex-CLI_One-Click_Kit.bat`. | A black window opens. |
| 3 | If a warning appears, confirm the file came from this repository, then choose **More info → Run anyway**. | The environment check screen. |
| 4 | If it says Node.js is missing, install it, then **close the window and run again**. | `[OK] Node.js … 확인` |
| 5 | When asked to install Codex, type `y` → `Enter`. It usually takes 1–2 minutes. | `[OK] 설치 완료!` (installed) |

- The install command is `npm install -g @openai/codex`.
- It installs to npm's default location, `%APPDATA%\npm`.
- If you answer `y` to the automatic Node.js install, the kit runs `winget install -e --id OpenJS.NodeJS.LTS` **with the agreement-accepting options (`--accept-source-agreements --accept-package-agreements`)**. To read the terms first, answer `n` and install it yourself.
- OpenAI also offers an install script besides npm ([openai/codex](https://github.com/openai/codex)). If you already installed Codex that way, the kit uses that `codex`. In that case do not use menu `4` (update); it installs a second copy with npm. Menu `7` (remove) removes only the npm installation.

## 6. Quick start

1. Double-click `Codex-CLI_One-Click_Kit.bat`.
2. On the first run a welcome screen appears. Press **just `Enter`** (edit mode), or type `R` (read only) and press `Enter`.
3. When the screen pauses, press any key.
4. If asked to install Codex, type `y` → `Enter`. (You are not asked if it is already installed.)
5. On the sign-in screen choose **Sign in with ChatGPT**, then sign in in the browser that opens.
6. In the black window, type your request and press `Enter`: `Explain which files are in this folder`
7. To finish, type `/quit` or press `Ctrl` + `C`.

> ⚠️ On the first run **the working folder is the folder that contains the kit**. To work on your own files, use menu `2` (start in another folder).

## 7. Running the kit

| Who | Where | What |
|---|---|---|
| Everyone | File Explorer | Double-click `Codex-CLI_One-Click_Kit.bat` |
| Developers | A terminal opened in your working folder | Type the full path of the `.bat` file |

> Even from a terminal, `Enter`/`1` starts in **the folder you used last time**. To use the terminal's folder, choose menu `2` → `1`.

After the first run you see this menu (the real screen, in Korean).

```text
============================================
           Codex 한 번에 켜기  (원클릭 키트)
============================================
  상태 : 설치됨   codex-cli (설치된 버전)
  모드 : 이 폴더 안에서 파일도 만들 수 있음
  폴더 : C:\example\work
============================================

    /==================================\
    |      >>>   [  ENTER  ]   <<<      |
    \==================================/
     엔터(Enter) 키 한 번이면 바로 시작

    [1] 코덱스 시작
    [2] 다른 폴더에서 시작
    [3] 설치 / 다시 설치
    [4] 업데이트 (최신 버전으로)
    [5] 모드 바꾸기 (파일수정 <-> 읽기전용)
    [6] 안 될 때 (자동 진단)
    [H] 사용법       [Q] 끄기
  ----- 조심해서 쓰는 메뉴 -----
    [7] 제거 (Codex 지우기)
============================================
```

Meaning: status (installed + version), mode, folder; `[1]` start, `[2]` start in another folder, `[3]` install, `[4]` update, `[5]` change mode, `[6]` diagnose, `[H]` help, `[Q]` quit, `[7]` remove.

## 8. Settings

### Everyone: settings changed from the menu

| Setting | Where to change | Stored in |
|---|---|---|
| Mode (edit files / read only) | Menu `5` → `1` (or `Enter`) means edit files; any other input means read only | `%LOCALAPPDATA%\codex-cli-one-click-kit\mode.txt` |
| Last working folder | Saved automatically when you start | `lastdir.txt` in the same folder |
| First-run flag | Automatic | `welcomed.txt` in the same folder |

- `%LOCALAPPDATA%` is usually `C:\Users\(your name)\AppData\Local`.
- If the settings file has unreadable content, the kit uses the safer **read only** mode.
- If saving fails, the kit tells you and keeps your choice only until you close the window.
- To reset the settings, delete that folder (it is separate from your Codex sign-in and history).

### Developers and maintainers: environment variables

**You do not need to set any environment variable.** For reference:

| Name | Description |
|---|---|
| `CODEX_HOME` (optional) | Changes the folder for Codex settings, sign-in and history. The kit never creates or changes it. If you set it, **the folder must exist** or Codex will not start. Without it the folder is `%USERPROFILE%\.codex`. |
| `OPENAI_API_KEY` (optional) | Used when you sign in with an API key. The kit does not read it. |
| `PATH` | While the kit runs, it puts `%APPDATA%\npm` in front. |
| `NoDefaultCurrentDirectoryInExePath` | The kit sets it to `1` so that a same-named program in the working folder is not run instead. When Codex opened from this window uses `cmd` to run a program in the current folder, it must write `.\name`. |

To add an environment variable: search **"Edit environment variables for your account"** in the Start menu → **New** → enter name and value → OK → close the window and run again.

Signing in with an API key (PowerShell, after registering the variable):

```powershell
$env:OPENAI_API_KEY | codex login --with-api-key
```

> ⚠️ Do not type the API key directly on the command line, and do not save it to a file in the kit folder.

## 9. Usage

### Menu

| Input | Function | Notes |
|---|---|---|
| `Enter` or `1` | Start Codex | Starts in the remembered folder |
| `2` | Start in another folder | See the table below |
| `3` | Install / reinstall | Installs only if you type `y` |
| `4` | Update | Installs the latest version without asking |
| `5` | Change mode | Remembered |
| `6` | Diagnose | Saves `진단결과.txt` |
| `7` | Remove | Asks before removing |
| `H` | Help | Help screen |
| `Q` | Quit | Closes |

Type the number or letter and press `Enter`. Spaces around it are ignored; any other value shows a hint and returns to the menu.

### `2` Start in another folder

| Input | Folder |
|---|---|
| `1` | The current folder (where the kit was launched; after a start, the folder used last) |
| `2` | `%USERPROFILE%\Desktop` |
| `3` | `%USERPROFILE%\Documents` |
| `4` | `%USERPROFILE%\Downloads` |
| `5` | Create a new folder (in Desktop, Documents or the current folder). It does not start if the name already exists. |
| `6` | Paste a folder path |
| `B` | Back |

> On PCs where OneDrive has moved the Desktop or Documents, `2` and `3` may point to a different folder. In that case paste the real path with `6`.
> To copy a folder path: click the address bar at the top of File Explorer → `Ctrl` + `C`.

### Modes

| Mode | Meaning | Use it when |
|---|---|---|
| **Edit files** (default) | The AI can create and change files in the **current folder and the temporary folder** (Codex default settings). It can still **read** files outside the folder. | You want real results |
| **Read only** | The AI does not change files. | You only want explanations, or you are trying it for the first time |

> ⚠️ If Codex **asks for approval and you accept**, it may act beyond the limits above. Files can change even in read-only mode, so decline if you are not sure what it is.

### Try asking

```text
Explain which files are in this folder
Tell me in simple words what this code does
Make a simple notepad program
```

Type `/` in Codex to see the list of commands you can use.

## 10. How it works

| Step | What the kit does |
|---|---|
| 1 | Checks that `node` and `npm` exist. If not, it explains and ends. |
| 2 | Checks whether `codex` is installed. |
| 3 | On the first run, asks for the mode on a welcome screen. |
| 4 | When you choose to start and Codex is missing, asks whether to install it. |
| 5 | Moves to the remembered folder, or stays in the current one if it is gone. |
| 6 | In edit mode inside a personal folder, asks whether to continue. Only `Enter` or `Y` proceeds. |
| 7 | If there is no sign-in file, shows a sign-in hint. |
| 8 | Runs `codex --sandbox workspace-write` or `codex --sandbox read-only`. |
| 9 | When Codex ends, returns to the menu. |

"Personal folder" means your account folder, Desktop, Documents, Downloads, the top of a drive, the Windows folder and `System32`, and the top, Desktop and Documents of OneDrive. Folders not on this list are not asked about. **Subfolders of the listed folders, such as a folder on the Desktop, are not asked about either.**

## 11. Commands

The menu is usually enough. These are for typing in a terminal. Run them in **your working folder** (open the folder, right-click an empty area → "Open in Terminal").

> If PowerShell says "running scripts is disabled", type `codex.cmd` instead of `codex` and `npm.cmd` instead of `npm`.

| Command | Meaning |
|---|---|
| `codex` | Start an interactive session |
| `codex "task description"` | Give a task right away |
| `codex exec "task"` | Run once without a conversation |
| `codex resume` | Continue an earlier conversation |
| `codex --version` | Show the version |
| `codex doctor` | Codex's own diagnosis |
| `codex login` | Sign in |
| `codex login status` | Show sign-in status |
| `codex logout` | Sign out |
| `codex --sandbox read-only` | Start in read-only mode |
| `codex --sandbox workspace-write` | Allow changes only in the current and temporary folders |
| `npm install -g @openai/codex@latest` | Update to the latest (menu `4`) |
| `npm uninstall -g @openai/codex` | Remove the program (menu `7`) |

Inside Codex, finish with `/quit` or `/exit`.

## 12. Test, build and deploy (developers and maintainers)

| Item | Details |
|---|---|
| Build | None. It is a batch file and is not compiled. |
| Automated tests | Run the command below from the repository root |
| Lint and type check | Not configured. |
| Deploy | Merge into `main`, then create a version tag and GitHub Release and attach the ZIP. There is no server deployment. |

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\launcher.tests.ps1
```

- **Safety:** uses fake `npm`, `codex`, `node` and temporary folders only. No real install, removal or sign-in.
- **Expected result:** the last line shows `실패 0` (0 failures).
- **Not covered:** real installation over the internet, real sign-in, real AI answers.

**Care when editing files**

- The `.bat` file must be **CP949 encoded with CRLF line endings**. Saving it as UTF-8 breaks the Korean text or makes commands run wrongly.
- `.gitattributes` keeps CRLF for `.bat`.
- ⚠️ On a PC with the real `codex` installed, do not test the `.bat` by redirecting input from a file. When the input runs out, the start action repeats and `codex` may be called again and again.

## 13. Update summary

<details>
<summary><b>v3.5 (2026-12-25) — safety hardening</b></summary>

- The remove menu no longer deletes the whole settings folder; you can only choose to sign out.
- The kit no longer overwrites `CODEX_HOME`.
- Fake `codex`, `node` or `npm` in the working folder are not executed.
- Folders containing `( ) & % !` start correctly.
- Every way of starting checks for personal folders.
- If the mode settings file is damaged or cannot be saved, the safer choice you made is kept.
- Failed install, update, removal, sign-out and Node.js install are no longer reported as success.
- If the diagnosis file cannot be saved, the new result is shown on screen instead of the old file.
- The hint about `/help`, which Codex does not have, now says to type `/`.
- When starting in read-only mode, a note now warns about approval requests.
- Automated tests were added (109).
- PDF documents were removed; only Markdown documents are kept.

</details>

<details>
<summary><b>v3.4 (2026-06-18) — new menu and documents</b></summary>

- The menu was reorganized and a one-press `Enter` start was added.
- The remove menu was moved to the very bottom.
- The default mode became edit files.
- The license changed from MIT to **Apache License 2.0**.
- Korean and English documents were added.

</details>

<details>
<summary><b>v1.0 (2026-04-20) — first release</b></summary>

- The first version with Node.js and npm checks, automatic Codex install and a folder menu.
- This version was distributed under the **MIT License**. [Releases](https://github.com/sodam-ai/Codex-CLI_One-Click_Kit/releases)

</details>

## 14. Files and documents

### Repository layout

```text
Codex-CLI_One-Click_Kit/
├─ Codex-CLI_One-Click_Kit.bat    # launcher
├─ README.md                      # manual (Korean, default)
├─ README.en.md                   # manual (English)
├─ 왕초보_시작_가이드.md
├─ Beginner_Guide_EN.md
├─ 오류대처_명령어_치트시트.md
├─ LICENSE                        # Apache License 2.0
├─ tests/
│  └─ launcher.tests.ps1          # automated tests
├─ .gitattributes                 # line-ending rules
└─ .gitignore                     # files kept out of the repository
```

### Created when you run it

| Item | Location |
|---|---|
| Kit settings | `%LOCALAPPDATA%\codex-cli-one-click-kit\` |
| Codex sign-in, settings, history | `%USERPROFILE%\.codex\` (or the `CODEX_HOME` folder) |
| Diagnosis result | `진단결과.txt` in the kit folder |
| Codex program | `%APPDATA%\npm` |

## 15. Workflow

> **If a diagram looks like code:** the pictures below are written in a text format called Mermaid. The GitHub web page draws them. Some editors and viewers show only the code; the table under each diagram says the same thing.

### 15-1. Overall flow

From double-click, through using Codex, back to the menu.

```mermaid
flowchart TD
    A["Double-click"] --> B{"Node.js and npm present?"}
    B -- "no" --> C["Show install help and end"]
    B -- "yes" --> D{"First run?"}
    D -- "yes" --> E["Choose mode on welcome screen"]
    D -- "no" --> F["Menu screen"]
    E --> G["Use Codex"]
    F -- "Enter, 1, 2" --> G
    G -- "/quit" --> F
    F -- "Q" --> H["End"]
```

| Order | What happens |
|---|---|
| 1 | You double-click. |
| 2 | If Node.js or npm is missing, install help is shown and the kit ends (with winget it offers to install Node.js). |
| 3 | On the first run you choose a mode on the welcome screen and start right away. |
| 4 | Afterwards you start from the menu with `Enter`, `1` or `2`. |
| 5 | `/quit` ends Codex and returns to the menu; `Q` closes the window. |

### 15-2. Decisions when starting

What the kit checks between your choice and Codex opening.

```mermaid
flowchart TD
    S["Choose start"] --> I{"Is Codex installed?"}
    I -- "no" --> J{"Install it?"}
    J -- "n" --> M["Back to menu"]
    J -- "y" --> K["Install with npm"]
    K -- "failed" --> M
    K -- "succeeded" --> L{"Which mode?"}
    I -- "yes" --> L
    L -- "read only" --> R["Start read only"]
    L -- "edit files" --> N{"Personal folder?"}
    N -- "no" --> W["Start with edit files"]
    N -- "yes" --> O{"Continue?"}
    O -- "Enter or Y" --> W
    O -- "other" --> M
```

| Check | Result |
|---|---|
| Codex missing | Asks to install; if refused or failed, back to the menu |
| Read only | `codex --sandbox read-only` |
| Edit files, ordinary folder | `codex --sandbox workspace-write` |
| Edit files, personal folder | Starts with `Enter`/`Y`, otherwise does not start |

### 15-3. How the mode changes

The chosen mode is saved and used next time.

```mermaid
stateDiagram-v2
    direction LR
    state "Edit files" as Write
    state "Read only" as Read
    [*] --> Write : no settings file, or write
    [*] --> Read : read, or unknown value
    Write --> Read : choose 2 in menu 5
    Read --> Write : choose 1 in menu 5
```

| Situation | Mode |
|---|---|
| No settings file | Edit files |
| Unreadable settings content | Read only |
| `1` or `Enter` in menu `5` | Edit files |
| Any other input in menu `5` | Read only |
| Saving failed | Your choice, only until the window closes |

## 16. Architecture

How the parts on your PC connect to internet services.

```mermaid
flowchart LR
    subgraph PC["Your PC (Windows)"]
        U["User"] --> KIT["One-click kit (.bat)"]
        KIT --> NPM["Node.js and npm"]
        KIT --> CLI["Codex CLI"]
        KIT --> KD["Kit settings folder"]
        KIT --> DG["진단결과.txt"]
        CLI --> CH["Codex settings folder"]
        CLI --> WD["Working folder"]
    end
    subgraph NET["Internet"]
        REG["npm registry"]
        WG["winget package source"]
        AI["OpenAI service"]
    end
    NPM --> REG
    KIT -- "automatic Node.js install" --> WG
    CLI --> AI
    KIT -- "connection check in diagnosis" --> AI
```

| Part | Role |
|---|---|
| One-click kit | Shows the menu and runs commands for you |
| Node.js and npm | Install, update and remove Codex |
| Codex CLI | Talks with the AI and works with files in the working folder |
| Kit settings folder | Remembers mode and last folder |
| Codex settings folder | Sign-in, settings, history |
| npm registry | Where `@openai/codex` is downloaded from |
| winget package source | Only if you choose the automatic Node.js install |
| OpenAI service | Sign-in and AI answers. Diagnosis only checks the connection with `ping` |

## 17. Security and data flow

The order in which information moves when you make a request.

```mermaid
sequenceDiagram
    actor U as User
    participant K as One-click kit
    participant N as npm
    participant C as Codex CLI
    participant F as Working folder
    participant O as OpenAI
    U->>K: Double-click, then Enter
    opt When Codex is missing
        K->>U: Install it?
        U->>K: y
        K->>N: npm install -g @openai/codex
    end
    K->>C: codex --sandbox chosen mode
    opt First sign-in
        C->>O: Sign in through the browser
        O-->>C: Sign-in data
    end
    U->>C: Request
    C->>F: Read files (write too in edit mode)
    C->>O: Send the request and the content needed
    O-->>C: Answer
    C-->>U: Show the result
    U->>C: /quit
    C-->>K: End, back to the menu
```

| Information | Where it goes |
|---|---|
| Your requests and file content Codex reads | **OpenAI servers** |
| Sign-in data | The Codex settings folder on your PC |
| Mode and last folder path | The kit settings folder on your PC |
| Diagnosis result | `진단결과.txt` on your PC |
| Collection or upload by the kit itself | None. (The kit's only network use is the install/update commands and the connection check in diagnosis) |

### Rules to follow

- **Do not type passwords, API keys, ID numbers or other personal data, or company secrets.** Do not open Codex in a folder that holds such files.
- **Check AI-written code and commands yourself before running them.** When unsure, use read only.
- Read each approval request from Codex before accepting it. Decline if unsure.
- Even in read-only mode files can be **read**, and what is read may be sent to OpenAI.
- On a shared computer run `codex logout` when you finish.
- `진단결과.txt` hides your account folder path as `[내 폴더]`. **Paths in other locations remain**, so check before sharing it.
- Turning on two-factor authentication (MFA) for your ChatGPT account is recommended.

## 18. Troubleshooting

| Symptom | Fix |
|---|---|
| The window closes right after double-click | Download the ZIP again and extract it (section 4). |
| Korean text looks broken | If the `.bat` was re-saved, download the original again. |
| "Node.js 가 필요합니다" (Node.js is required) | Install Node.js, close the window and run again. |
| `[X] 자동 설치가 끝까지 되지 않았습니다` (automatic install did not finish) | If it is already installed, reopen the window. Otherwise install it yourself. |
| `[X] 설치에 실패했습니다` (install failed) | Check the internet and install again with menu `3`. |
| `[X] 설치는 끝났지만 codex 명령을 찾지 못했습니다` (installed, but the codex command was not found) | Close the window and run again. If it persists, restart the PC and check menu `6`. |
| `[X] 업데이트 실패` / `[X] 제거에 실패했습니다` (update or removal failed) | Close every running Codex and try again. |
| `[안내] 이 선택을 저장하지 못했습니다` (choice could not be saved) | Check that `%LOCALAPPDATA%\codex-cli-one-click-kit` and its files are not read-only. |
| `[X] 진단 결과를 파일로 저장하지 못했습니다` (diagnosis file not saved) | Move the kit folder somewhere writable and clear read-only on `진단결과.txt`. |
| `CODEX_HOME points to ... does not exist` | Create that folder or fix the `CODEX_HOME` value. |
| The sign-in page does not open | Paste the address shown on screen into a browser, or try `codex login --device-auth`. |
| `429` / "Too many requests" | A usage limit. Try again after the time shown. |
| PowerShell says "running scripts is disabled" | Type `codex.cmd` (for npm, `npm.cmd`). |

If you are still stuck, run menu `6` and see the [cheat sheet](./오류대처_명령어_치트시트.md).

## 19. Frequently asked questions

**Q. Can I use it without knowing how to code?**
Yes. Type what you want to do. You still need to check the result yourself.

**Q. Is it free?**
The kit is free. Codex limits and charges follow OpenAI's plans (section 3).

**Q. Does it work on a smartphone?**
No. Windows PCs only.

**Q. Is it an official OpenAI program?**
No. It is an unofficial helper made by SoDam AI Studio.

**Q. Can my files be deleted?**
The kit does not delete your files. In edit mode the AI can change or delete files in the working folder, so back up important folders first or use read only.

**Q. How do I get a new version of the kit?**
Download the ZIP again and replace the `.bat`. Your settings stay.

## 20. Removal

### Remove Codex CLI

1. In the menu type `7` → `y`.
2. "로그아웃할까요?" (sign out?) — answer `n` if you will use it again, `y` to delete the sign-in data.
3. `[OK] 프로그램 제거를 마쳤습니다.` means it worked.

The settings and history folder (such as `%USERPROFILE%\.codex`) is **not deleted**, because other Codex programs may use the same folder. To delete it, check its contents and delete it yourself. If sign-out fails, the program is still removed and the sign-in data remains.

### Remove the kit

Delete the kit folder. To remove its settings too, delete `%LOCALAPPDATA%\codex-cli-one-click-kit`.

## 21. Legal, copyright, license and commercial use

> This is a summary for reference, not legal advice. Legal effect comes from the [`LICENSE`](./LICENSE) text and each service's terms. Get professional advice before distributing it commercially or using it in a business.

### License of this kit

| Item | Details |
|---|---|
| License | **Apache License, Version 2.0** |
| SPDX identifier | `Apache-2.0` |
| Copyright | **Copyright 2026 SoDam AI Studio** |
| Covers | The code (`.bat`, test script) and documents in this repository |
| Official text | <https://www.apache.org/licenses/LICENSE-2.0> |

| You may | You must | Not granted |
|---|---|---|
| Use, copy, modify, fork, redistribute and sell (commercial use included) | Give a copy of the license, mark files you changed, keep existing copyright, trademark and attribution notices | Using the "SoDam AI Studio" name or marks as endorsement or promotion |

- There is no duty to publish your source code.
- Contributors grant use of their related patents; that grant ends if you start patent litigation (section 3).
- Provided **"as is", without warranty**, with limited liability (sections 7 and 8).
- **v1.0 of 2026-04-20 was distributed under the MIT License.** MIT rights for copies received then remain.

### External programs and services used with it

This repository **does not include or redistribute** the programs below. Each has its own terms.

| Item | License or terms | Source |
|---|---|---|
| Codex CLI (`@openai/codex`) | Apache-2.0 (OpenAI) | <https://github.com/openai/codex> |
| Node.js | MIT License plus licenses of several bundled components | <https://github.com/nodejs/node/blob/main/LICENSE> |
| npm CLI | Artistic-2.0 | <https://github.com/npm/cli> |
| winget | MIT License. Installed packages have their own terms | <https://github.com/microsoft/winget-cli> |
| OpenAI services (account, API, AI answers) | OpenAI terms and policies | [Terms of use](https://openai.com/policies/terms-of-use/) · [Usage policies](https://openai.com/policies/usage-policies/) · [Privacy policy](https://openai.com/policies/privacy-policy/) |

### Commercial use

- **The kit itself** may be used commercially under Apache-2.0.
- Commercial use of the **Codex service and AI output** depends on OpenAI's terms, your plan, and other people's rights that may be mixed into the output. This kit's license does not grant that.
- In a company, check its security and privacy policy first. Entering other people's personal data may create duties under laws such as Korea's Personal Information Protection Act or the EU GDPR.

### Trademarks and the name — an open point

- OpenAI, Codex and ChatGPT are trademarks of OpenAI. Windows is a trademark of Microsoft; Node.js of the OpenJS Foundation.
- The project name contains `Codex`. [OpenAI's brand guidelines](https://openai.com/brand/) ask third parties not to put OpenAI names and trademarks into their product names. **Whether this name complies has not been confirmed.** Review the name before forking or distributing it commercially.

## 22. Disclaimer

- This kit is provided **"as is", without warranty**. You are responsible for the results of using it.
- AI answers, code and commands can be wrong. **Always check them yourself.**
- Back up important data first.

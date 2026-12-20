# Getting started with Git

Git tracks changes to files on your computer. GitHub hosts the project's
repository, which contains the files and their history. **Cloning** creates a
working copy on your computer. You only need to clone once.

If you just want to play, finish steps 1–3. You can clone a public repository
without a GitHub account. Private repositories require an account with access.

## 1. Install the tools

1. Follow [Set up Visual Studio](README.md#1-set-up-visual-studio) for the C++
   workload and SDK. Install [Git for Windows](https://git-scm.com/download/win)
   with the option that makes Git available from the command line.
2. Close and reopen Visual Studio and any terminals that were open during
   installation. Open the Windows Start menu, type **PowerShell**, and open it.
3. Type `git --version` and press Enter. A version number means Git is ready.
   If Windows can't find Git, check the command-line option in the Git installer.

## 2. Choose one way to clone

Use **Clone** rather than **Download ZIP** for this project. Blackjack tracks
SDL2 as a Git **submodule**, a second repository pinned to a particular
version. The installer needs Git metadata to download missing SDL files.

If you plan to publish changes without write access to the original project,
[fork Blackjack on GitHub](https://docs.github.com/en/pull-requests/how-tos/work-with-forks/fork-a-repo)
first. A fork is your own copy on GitHub. Use **Code → HTTPS** on your fork
to copy its URL and substitute it for the URL below.

### Option A. PowerShell

Open PowerShell and run these lines one at a time. They create a
`Projects` folder under your Windows user folder, download Blackjack and SDL2,
then move into the folder containing `Blackjack.sln`.

```powershell
New-Item -ItemType Directory -Force "$HOME\Projects"
Set-Location "$HOME\Projects"
git clone --recurse-submodules https://github.com/PikaChief/Blackjack.git
Set-Location .\Blackjack
```

If Git says the destination already exists, check whether it contains your
previous clone. Open that folder or choose another destination. Keep any
existing work. Continue to [step 3](#3-check-the-download-and-build-sdl2).

### Option B. Visual Studio 2026

1. Select **Clone a repository** on the start screen. With Visual Studio
   already open, use **Git → Clone Repository**.
2. Paste `https://github.com/PikaChief/Blackjack.git` into **Repository
   location**. Choose a local **Path** ending in a new or empty folder such
   as `Blackjack`. Note the full path.
3. Select **Clone**. If prompted, sign in to GitHub in the browser.
4. Open `Blackjack.sln` from the cloned folder if it didn't open automatically.
   Select **View → Terminal** and choose a PowerShell profile.
5. Run `Get-Location` to see the terminal's current folder. If needed, type
   `Set-Location "C:\path\to\Blackjack"`, replacing the example path with
   the full path from step 2.

Microsoft's [Visual Studio cloning guide](https://learn.microsoft.com/visualstudio/version-control/git-clone-repository?view=visualstudio)
includes screenshots.

## 3. Check the download and build SDL2

In the same PowerShell window or Visual Studio terminal, run

```powershell
Test-Path .\Blackjack.sln
git status
git submodule status
```

The first command should print `True`. If it prints `False`, move to the
folder containing the solution. The inner `Blackjack` folder contains the
C++ project, one level below the solution.

Git should show your current branch and a line for `Dependencies/SDL`.
A leading `-` on that line means SDL still needs to be downloaded. The
installer handles this automatically. A leading `+` means the checked-out
version differs from the project's pin. Check for local changes before
switching versions.

```powershell
.\Blackjack\tools\install_sdl_visual_c.bat
```

When you see **SDL is ready for Blackjack.**, continue to
[Build and play](README.md#3-build-and-play). You can stop here if you
only want to play.

## Get updates later

Open the same repository on the branch you originally cloned. Check
`git status` or **View → Git Changes** first. If you have local changes,
save them in a commit before updating.

- **PowerShell** — Run `git pull --ff-only`. If Git reports that the branches
  have diverged, stop and review the local commits before continuing.
- **Visual Studio** — Select **Git → Pull**.

If the update changes the SDL pin, run `git -C Dependencies/SDL status`.
If that checkout has no work you want to retain, run
`git submodule update --init -- Dependencies/SDL` from the solution folder,
then repeat the SDL installer. Pulling from a fork updates from your fork.
Use GitHub's **Sync fork** first to bring in changes from the original project.

## Optional. Save and share your first change

A **branch** gives your edits their own line of history. **Staging** selects
the edits to include in a **commit**, a local snapshot. **Pushing** publishes
commits to GitHub. You can commit locally without pushing.

Before your first commit, replace the example name and email below with
your own. These commands configure this repository only. Commit information
can become public, so use your GitHub-provided no-reply address if preferred.
See [GitHub's Git setup guide](https://docs.github.com/en/get-started/git-basics/set-up-git).

```powershell
git config user.name "Your Name"
git config user.email "you@example.com"
```

Choose one column below. The example assumes you want to edit `README.md`.

| Step | PowerShell | Visual Studio 2026 |
| --- | --- | --- |
| Create a branch | `git switch -c improve-readme` | **Git → New Branch**, name it `improve-readme`, and check it out. |
| Edit and review | Save the file, then run `git diff -- README.md`. | Save the file, then double-click it in **Git Changes** to review the edits. |
| Stage the file | `git add README.md` | Select **+** next to `README.md`. |
| Commit locally | `git commit -m "Clarify setup instructions"` | Enter a message and choose **Commit Staged**. |
| Publish if ready | `git push -u origin improve-readme` | Select **Push** or **Publish Branch** in **Git Changes**. |

Before publishing, run `git remote -v` to see where `origin` points. You
need write access to that repository. Follow any browser sign-in prompts.
To propose your changes, open the branch on GitHub and choose
**Compare & pull request**. See Microsoft's [guide to staging and committing](https://learn.microsoft.com/en-us/visualstudio/version-control/git-make-commit)
for more detail.

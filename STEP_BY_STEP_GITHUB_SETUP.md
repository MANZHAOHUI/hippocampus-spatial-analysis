# Step-by-Step GitHub Repository Setup Guide

This guide will walk you through creating and populating your GitHub repository on Duke HPC.

## Part 1: Copy Files to HPC (Run These Commands in Order)

### Step 1: Connect to Duke HPC

```bash
# From your local computer, SSH into Duke HPC
ssh zm77@dcc-login.oit.duke.edu

# You should see the Duke HPC welcome message
```

### Step 2: Navigate to Target Directory

```bash
# Create the GITHUB directory if it doesn't exist
mkdir -p /hpc/group/adrc/zm77/GITHUB

# Navigate to it
cd /hpc/group/adrc/zm77/GITHUB

# Verify location
pwd
# Should output: /hpc/group/adrc/zm77/GITHUB
```

### Step 3: Copy Repository Files from Working Directory

All files have been prepared in `/home/claude/hippocampus-spatial-analysis`. Now copy them to your directory:

```bash
# Copy the entire repository structure
cp -r /home/claude/hippocampus-spatial-analysis /hpc/group/adrc/zm77/GITHUB/

# Navigate into the copied directory
cd /hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis

# Verify all files copied correctly
ls -la
```

You should see:
```
.gitignore
CHANGELOG.md
CONTRIBUTING.md
INSTALLATION_STEPS.md
LICENSE
README.md
docs/
examples/
scripts/
```

### Step 4: Verify Script Files

```bash
# Check scripts directory
ls -la scripts/

# You should see these files:
# - slurm_hippocampus_pipeline.sh
# - complete_analysis_pipeline.R
# - submit_pipeline.sh
# - setup_environment.sh
# - monitor_jobs.sh
# - check_results.sh
# - test_pipeline.sh
# - setup_hpc_pipeline.sh
# - download_data.sh

# Verify they are executable
ls -la scripts/*.sh | grep rwxr-xr-x

# If not executable, make them so:
chmod +x scripts/*.sh
```

## Part 2: Initialize Git Repository

### Step 5: Initialize Git

```bash
# Make sure you're in the repository root
cd /hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis

# Initialize git repository
git init

# Configure your Git identity (if not already done)
git config --global user.name "Manzhaohui Zhao"
git config --global user.email "zm77@duke.edu"

# Verify configuration
git config --list | grep user
```

### Step 6: Stage All Files

```bash
# Add all files to git
git add .

# Check what will be committed
git status

# You should see all files in green, ready to be committed
```

### Step 7: Create Initial Commit

```bash
# Make the initial commit
git commit -m "Initial commit: Complete hippocampus spatial analysis pipeline v1.0"

# Verify commit
git log --oneline
# Should show your commit
```

## Part 3: Create GitHub Repository

### Step 8: Create Repository on GitHub

**On your local computer (with web browser):**

1. Go to https://github.com/MANZHAOHUI
2. Click the "+" icon in the top right
3. Select "New repository"
4. Fill in:
   - Repository name: `hippocampus-spatial-analysis`
   - Description: `Comprehensive HPC pipeline for hippocampus spatial transcriptomics analysis`
   - Make it **Public** (or Private if preferred)
   - **DO NOT** initialize with README, .gitignore, or license (we already have these)
5. Click "Create repository"

### Step 9: Connect Local Repository to GitHub

**Back on Duke HPC terminal:**

```bash
# Add the remote repository
git remote add origin https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git

# Verify remote was added
git remote -v

# You should see:
# origin  https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git (fetch)
# origin  https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git (push)
```

### Step 10: Push to GitHub

```bash
# Push to GitHub
git push -u origin main

# If you get an error about 'master' vs 'main', run:
git branch -M main
git push -u origin main

# Enter your GitHub credentials when prompted
# Username: MANZHAOHUI
# Password: (use personal access token, not your GitHub password)
```

**Important**: If you need to create a GitHub Personal Access Token:
1. Go to https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Give it a name: "Duke HPC Access"
4. Select scopes: `repo` (all repo permissions)
5. Click "Generate token"
6. Copy the token and use it as your password

### Step 11: Verify Upload

**On your local computer (web browser):**

1. Go to https://github.com/MANZHAOHUI/hippocampus-spatial-analysis
2. Verify all files are there:
   - README.md should display automatically
   - All directories should be visible
   - LICENSE file should be there

## Part 4: Set Up Repository Description and Topics

### Step 12: Add Repository Details on GitHub

**On GitHub website:**

1. Go to your repository: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis
2. Click the ⚙️ icon (Settings)
3. In the "About" section, add:
   - Description: `Production-ready HPC pipeline for spatial transcriptomics analysis of hippocampus tissue`
   - Website: (leave blank or add your lab website)
   - Topics: `bioinformatics`, `single-cell`, `spatial-transcriptomics`, `hpc`, `slurm`, `neuroscience`, `r`, `seurat`

### Step 13: Verify Repository Structure on GitHub

Your repository should now show:

```
hippocampus-spatial-analysis/
├── .gitignore
├── CHANGELOG.md
├── CONTRIBUTING.md
├── INSTALLATION_STEPS.md
├── LICENSE
├── README.md
├── docs/
│   └── USAGE.md
├── examples/
│   └── DATA_GUIDE.md
└── scripts/
    ├── slurm_hippocampus_pipeline.sh
    ├── complete_analysis_pipeline.R
    ├── submit_pipeline.sh
    ├── setup_environment.sh
    ├── monitor_jobs.sh
    ├── check_results.sh
    ├── test_pipeline.sh
    ├── setup_hpc_pipeline.sh
    └── download_data.sh
```

## Part 5: Test Cloning (Verification)

### Step 14: Test the Repository

```bash
# Navigate to a different directory
cd /tmp

# Clone your new repository
git clone https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git test-clone

# Navigate into it
cd test-clone

# Verify all files are there
ls -la

# Check a script
cat README.md | head -20

# Clean up test clone
cd ..
rm -rf test-clone

# Go back to your main repository
cd /hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis
```

## Part 6: Create GitHub Release (Optional but Recommended)

### Step 15: Create First Release on GitHub

**On GitHub website:**

1. Go to your repository
2. Click "Releases" (right sidebar)
3. Click "Create a new release"
4. Fill in:
   - Tag version: `v1.0.0`
   - Release title: `v1.0.0 - Initial Release`
   - Description:
   ```
   First stable release of the Hippocampus Spatial Analysis Pipeline
   
   Features:
   - Complete SLURM integration
   - Single-cell and spatial transcriptomics analysis
   - Cell type deconvolution
   - Differential expression analysis
   - Comprehensive documentation
   - Example data and usage guides
   
   Tested on Duke HPC environment.
   ```
5. Click "Publish release"

## Part 7: Make Updates (Future Use)

When you make changes to your code:

```bash
# Navigate to repository
cd /hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis

# Check status
git status

# Add changed files
git add <filename>
# Or add all changes:
git add .

# Commit with descriptive message
git commit -m "Description of changes"

# Push to GitHub
git push origin main
```

## Complete Command Summary

Here's the complete sequence of commands to run on Duke HPC:

```bash
# Part 1: Setup
cd /hpc/group/adrc/zm77/GITHUB
cp -r /home/claude/hippocampus-spatial-analysis .
cd hippocampus-spatial-analysis
chmod +x scripts/*.sh

# Part 2: Git Initialize
git init
git config --global user.name "Manzhaohui Zhao"
git config --global user.email "zm77@duke.edu"
git add .
git commit -m "Initial commit: Complete hippocampus spatial analysis pipeline v1.0"

# Part 3: Connect to GitHub (after creating repo on website)
git remote add origin https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git
git branch -M main
git push -u origin main

# Part 4: Verify
git log --oneline
git remote -v
```

## Troubleshooting

### Issue 1: Authentication Failed

```bash
# Solution: Use personal access token instead of password
# Create token at: https://github.com/settings/tokens
# Use token as password when pushing
```

### Issue 2: Repository Already Exists

```bash
# Solution: Add a number or remove existing one
# Either delete the old repo on GitHub or use a different name
git remote set-url origin https://github.com/MANZHAOHUI/hippocampus-spatial-analysis-v2.git
```

### Issue 3: Permission Denied

```bash
# Solution: Set up SSH key or use HTTPS with token
# For SSH:
ssh-keygen -t ed25519 -C "zm77@duke.edu"
cat ~/.ssh/id_ed25519.pub
# Add to GitHub: Settings > SSH and GPG keys > New SSH key
```

### Issue 4: Large Files

```bash
# If you get errors about file size:
# Check file sizes
find . -type f -size +50M

# Add large files to .gitignore
echo "large_file_name" >> .gitignore
git rm --cached large_file_name
git commit -m "Remove large file from tracking"
```

## Verification Checklist

Your repository is complete when:

- [ ] Repository visible at: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis
- [ ] README.md displays properly with badges and formatting
- [ ] All files and directories visible on GitHub
- [ ] Repository has description and topics
- [ ] Can clone repository successfully
- [ ] All scripts are executable (mode 755)
- [ ] LICENSE file present (MIT)
- [ ] Documentation complete (README, USAGE, etc.)

## Success! 🎉

Your repository is now:
- ✅ Created on GitHub
- ✅ Populated with all files
- ✅ Properly documented
- ✅ Ready to share and use
- ✅ Version controlled

## Next Steps

1. Share the repository URL: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis
2. Follow [INSTALLATION_STEPS.md](INSTALLATION_STEPS.md) to set up the pipeline
3. Read [USAGE.md](docs/USAGE.md) for detailed usage instructions
4. Start analyzing your data!

## Support

- Email: zm77@duke.edu
- GitHub Issues: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues
- Duke Research Computing: https://rc.duke.edu/

---

**Repository URL**: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis

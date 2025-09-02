#!/bin/bash

# Script to initialize and push the 1ClickProxy repository to GitHub

set -e

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}=== 1ClickProxy GitHub Repository Setup ===${NC}\n"

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo -e "${RED}Error: Git is not installed. Please install git first.${NC}"
    exit 1
fi

# Get GitHub username
read -p "Enter your GitHub username: " github_username
if [[ -z "$github_username" ]]; then
    echo -e "${RED}Error: GitHub username cannot be empty${NC}"
    exit 1
fi

# Update README with actual username
echo -e "${BLUE}Updating README with your GitHub username...${NC}"
find . -type f -name "*.md" -exec sed -i.bak "s/YOUR_USERNAME/$github_username/g" {} \;
find . -name "*.bak" -delete

# Initialize git repository
echo -e "${BLUE}Initializing Git repository...${NC}"
git init

# Add all files
echo -e "${BLUE}Adding files to repository...${NC}"
git add .

# Create initial commit
echo -e "${BLUE}Creating initial commit...${NC}"
git commit -m "Initial commit: 1ClickProxy - One-click proxy installation scripts"

# Set main branch
git branch -M main

echo -e "\n${GREEN}✅ Local repository initialized successfully!${NC}\n"

echo -e "${YELLOW}Next steps:${NC}"
echo -e "1. Create a new repository on GitHub:"
echo -e "   ${BLUE}https://github.com/new${NC}"
echo -e "   - Repository name: ${GREEN}1clickproxy${NC}"
echo -e "   - Description: ${GREEN}One-click proxy installation scripts for various proxy protocols${NC}"
echo -e "   - Make it ${GREEN}Public${NC}"
echo -e "   - ${RED}DO NOT${NC} initialize with README, license, or .gitignore\n"

echo -e "2. After creating the repository on GitHub, run these commands:"
echo -e "${BLUE}git remote add origin https://github.com/$github_username/1clickproxy.git${NC}"
echo -e "${BLUE}git push -u origin main${NC}\n"

echo -e "3. Optional: Add topics to your repository:"
echo -e "   proxy, socks5, vpn, privacy, bash, linux, ubuntu, debian\n"

echo -e "4. Optional: Enable GitHub Pages for documentation:"
echo -e "   Settings → Pages → Source: Deploy from branch → Main → /docs\n"

# Ask if user wants to copy the commands
read -p "Would you like me to generate the push commands for you? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "\n${GREEN}Run these commands:${NC}"
    echo "git remote add origin https://github.com/$github_username/1clickproxy.git"
    echo "git push -u origin main"
fi

echo -e "\n${GREEN}Repository is ready to be published! 🚀${NC}"

# Contributing to 1ClickProxy

First off, thank you for considering contributing to 1ClickProxy! It's people like you that make 1ClickProxy such a great tool. 🎉

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
  - [Reporting Bugs](#reporting-bugs)
  - [Suggesting Enhancements](#suggesting-enhancements)
  - [Pull Requests](#pull-requests)
- [Development Guidelines](#development-guidelines)
  - [Script Standards](#script-standards)
  - [Testing](#testing)
  - [Documentation](#documentation)
- [Style Guides](#style-guides)
  - [Git Commit Messages](#git-commit-messages)
  - [Shell Script Style Guide](#shell-script-style-guide)

## Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code. Please be respectful and constructive in all interactions.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

**Bug Report Template:**
```markdown
**Describe the bug**
A clear and concise description of what the bug is.

**To Reproduce**
Steps to reproduce the behavior:
1. Run command '...'
2. See error

**Expected behavior**
What you expected to happen.

**System Information:**
 - OS: [e.g., Ubuntu 20.04]
 - Shell: [e.g., bash 5.0]
 - Script version: [e.g., commit hash]

**Additional context**
Add any other context about the problem here.

**Logs**
```
Paste relevant logs here
```
```

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

- **Use case** - Explain why this enhancement would be useful
- **Proposed solution** - Describe how it should work
- **Alternatives** - What alternative solutions have you considered?
- **Additional context** - Add any other context or screenshots

### Pull Requests

1. Fork the repo and create your branch from `main`
2. If you've added code that should be tested, add tests
3. If you've changed functionality, update the documentation
4. Ensure the scripts pass testing
5. Make sure your code follows the style guide
6. Issue that pull request!

## Development Guidelines

### Script Standards

All proxy installation scripts should follow these standards:

```bash
#!/bin/bash

# Script: script-name.sh
# Description: Brief description of what the script does
# Author: Your Name
# Date: YYYY-MM-DD
# Version: 1.0.0

# Exit on error
set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function: Print colored output
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Function: Check requirements
check_requirements() {
    # Check OS compatibility
    # Check for root/sudo
    # Check dependencies
}

# Function: Install packages
install_packages() {
    # Package installation logic
}

# Function: Configure service
configure_service() {
    # Configuration logic
}

# Function: Generate credentials
generate_credentials() {
    # Password generation
    # User creation
}

# Function: Display results
display_results() {
    # Show credentials
    # Show next steps
}

# Main execution
main() {
    print_message "$GREEN" "Starting installation..."
    check_requirements
    install_packages
    configure_service
    generate_credentials
    display_results
    print_message "$GREEN" "Installation complete!"
}

# Run main function
main "$@"
```

### Testing

Before submitting a PR, test your scripts:

1. **Test on clean systems:**
   - Ubuntu 20.04, 22.04
   - Debian 10, 11
   - CentOS 8, 9

2. **Test scenarios:**
   - Fresh installation
   - Re-running the script
   - Different network configurations
   - Various system resources

3. **Verification checklist:**
   - [ ] Script exits cleanly on error
   - [ ] Service starts successfully
   - [ ] Credentials are generated and displayed
   - [ ] Proxy is accessible
   - [ ] Uninstall process works

### Documentation

- Update README.md if adding new features
- Add inline comments for complex logic
- Include usage examples
- Document any new dependencies

## Style Guides

### Git Commit Messages

- Use the present tense ("Add feature" not "Added feature")
- Use the imperative mood ("Move cursor to..." not "Moves cursor to...")
- Limit the first line to 72 characters or less
- Reference issues and pull requests liberally after the first line

**Commit Message Format:**
```
<type>: <subject>

<body>

<footer>
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc)
- `refactor`: Code refactoring
- `test`: Adding tests
- `chore`: Maintenance tasks

**Examples:**
```
feat: add shadowsocks installation script

- Add automated installation for shadowsocks-libev
- Include configuration generation
- Add systemd service setup

Closes #123
```

### Shell Script Style Guide

1. **Indentation:** Use 4 spaces (no tabs)

2. **Line Length:** Maximum 80 characters when possible

3. **Functions:** 
   - Use lowercase with underscores
   - Add function description comments

4. **Variables:**
   - Use UPPERCASE for constants/environment variables
   - Use lowercase for local variables
   - Always quote variables: `"$variable"`

5. **Error Handling:**
   ```bash
   # Good
   if ! command; then
       echo "Error: Command failed" >&2
       exit 1
   fi
   
   # Also good
   command || { echo "Failed"; exit 1; }
   ```

6. **Conditionals:**
   ```bash
   # Use [[ ]] for conditionals
   if [[ -z "$variable" ]]; then
       echo "Variable is empty"
   fi
   ```

7. **Comments:**
   ```bash
   # Section header
   #==============================================================================
   
   # Function description
   # Arguments:
   #   $1 - Description of first argument
   # Returns:
   #   0 - Success
   #   1 - Failure
   function_name() {
       # Implementation
   }
   ```

## Adding New Proxy Scripts

When adding support for a new proxy type:

1. **Create script** in appropriate directory:
   ```
   scripts/
   └── proxy-type/
       └── proxy-type-implementation.sh
   ```

2. **Follow template structure** (see Script Standards above)

3. **Update documentation:**
   - Add to README.md supported proxies table
   - Create usage examples
   - Add to troubleshooting guide

4. **Include configuration:**
   - Default configuration in `configs/`
   - Example client configurations

5. **Test thoroughly** on all supported platforms

## Questions?

Feel free to open an issue for:
- Clarification on guidelines
- Help with development setup
- Discussion about new features

## Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for contributing! 🚀

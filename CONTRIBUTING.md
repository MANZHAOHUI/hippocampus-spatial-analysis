# Contributing to Hippocampus Spatial Analysis Pipeline

Thank you for your interest in contributing! This document provides guidelines for contributing to this project.

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:

1. Check if the issue already exists in the [Issues](https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues) section
2. If not, create a new issue with:
   - Clear, descriptive title
   - Detailed description of the problem or suggestion
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - Your environment details (HPC system, R version, etc.)

### Submitting Changes

1. **Fork the repository**
   ```bash
   # Click "Fork" on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/hippocampus-spatial-analysis.git
   cd hippocampus-spatial-analysis
   ```

2. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/bug-description
   ```

3. **Make your changes**
   - Follow the existing code style
   - Add comments for complex logic
   - Update documentation if needed
   - Test your changes thoroughly

4. **Commit your changes**
   ```bash
   git add .
   git commit -m "Clear description of changes"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Create a Pull Request**
   - Go to the original repository
   - Click "New Pull Request"
   - Select your branch
   - Describe your changes clearly
   - Reference any related issues

## Coding Standards

### Shell Scripts
- Use bash for shell scripts
- Include proper error handling (`set -e`, `set -o pipefail`)
- Add comments explaining complex operations
- Use meaningful variable names
- Follow existing formatting style

### R Scripts
- Follow tidyverse style guide
- Use meaningful function and variable names
- Add roxygen2 comments for functions
- Handle errors gracefully with `tryCatch()`
- Document any assumptions or requirements

### Documentation
- Keep README.md up to date
- Document new features
- Include usage examples
- Update parameter descriptions

## Testing

Before submitting:

1. Test on your HPC environment
2. Ensure no existing tests break
3. Add tests for new features
4. Document any new dependencies

## Questions?

Feel free to reach out:
- Email: zm77@duke.edu
- GitHub Issues: [Create an issue](https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues)

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

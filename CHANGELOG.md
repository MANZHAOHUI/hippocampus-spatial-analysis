# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-11-10

### Added
- Initial release of Hippocampus Spatial Analysis Pipeline
- Complete SLURM integration with array job support
- Automated R package installation script
- Real-time job monitoring dashboard
- Results validation and summary script
- Test pipeline with synthetic data
- Interactive R session support
- Comprehensive documentation
- Example data guide
- Usage guide with troubleshooting
- MIT License
- Contributing guidelines

### Features
- Single-cell RNA-seq analysis pipeline
- Spatial transcriptomics integration
- Cell type deconvolution
- Differential expression analysis
- Publication-quality visualization
- Batch effect correction
- QC and filtering
- Automated report generation

### Pipeline Components
- `slurm_hippocampus_pipeline.sh`: Main analysis pipeline
- `submit_pipeline.sh`: Job submission interface
- `setup_environment.sh`: Environment and package setup
- `monitor_jobs.sh`: Real-time job monitoring
- `check_results.sh`: Results validation
- `test_pipeline.sh`: Pipeline testing
- `setup_hpc_pipeline.sh`: Master setup script

### Documentation
- README.md: Project overview and quick start
- USAGE.md: Comprehensive usage guide
- DATA_GUIDE.md: Example data and formats
- CONTRIBUTING.md: Contribution guidelines
- CHANGELOG.md: Version history

### Supported Systems
- SLURM-based HPC clusters
- R >= 4.3.0
- Linux/Unix operating systems

## [Unreleased]

### Planned Features
- GPU acceleration support
- Additional QC metrics
- Integration with more spatial platforms
- Automated parameter optimization
- Web-based results viewer
- Docker/Singularity containers
- Snakemake workflow integration

### Planned Improvements
- Enhanced error handling
- More visualization options
- Performance optimizations
- Extended documentation
- Video tutorials
- Additional example datasets

---

## Version History

### Version Numbering
- Major: Breaking changes
- Minor: New features, backwards compatible
- Patch: Bug fixes, minor improvements

### Support
- Current version: 1.0.0
- Supported: 1.x.x
- Email: zm77@duke.edu
- Issues: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues

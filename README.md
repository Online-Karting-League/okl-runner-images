# OKL Runner Images

<div>
  <img src="https://img.shields.io/badge/Status-WIP-blue" alt="Status">
  <a href="https://github.com/Online-Karting-League/okl-runner-images/actions/workflows/ubuntu-deploy.yaml">
    <img src="https://github.com/Online-Karting-League/okl-runner-images/actions/workflows/ubuntu-deploy.yaml/badge.svg" alt="Ubuntu Deploy">
  </a>
</div>

## What is this?

Self-hosted GitHub Actions runner images for the Online Karting League, used with [Actions Runner Controller (ARC)](https://github.com/actions/actions-runner-controller).

Released as Docker images on the [GitHub Container Registry](https://github.com/Online-Karting-League/okl-runner-images/pkgs/container/okl-runner-images).

### Ubuntu

[`Ubuntu.Dockerfile`](Ubuntu.Dockerfile) builds on the official [`actions-runner`](https://github.com/actions/runner/pkgs/container/actions-runner) image (Ubuntu 24.04) and adds the system packages and libraries GitHub installs on its hosted `ubuntu-24.04` runners, taken from [`toolset-2404.json`](https://github.com/actions/runner-images/blob/main/images/ubuntu/toolsets/toolset-2404.json):

- the `apt` packages from `vital_packages`, `common_packages` and `cmd_packages`
- Python 3 with `pip` and `venv`, `zstd`, `git-lfs`
- the runtime libraries Chromium, Electron and Playwright need
- the GitHub CLI (`gh`) and `yq`

Left out on purpose: language toolchains and SDKs (Node, Python versions, Java, .NET, Go, …), browsers and databases. Install them with the `setup-*` actions or run them as service containers.

## Usage

Point the runner container of an ARC runner scale set at the image:

```yaml
template:
  spec:
    containers:
      - name: runner
        image: ghcr.io/online-karting-league/okl-runner-images:latest
        command: ['/home/runner/run.sh']
```

Tags: `latest` is the newest stable release, `main` the newest build of the `main` branch, and `<major>.<minor>` or `<version>` pin a specific release.

## Development

To build the image locally:

```sh
docker build -f Ubuntu.Dockerfile -t okl-runner-images .
```

The [Ubuntu Deploy](.github/workflows/ubuntu-deploy.yaml) workflow builds the image on every pull request and pushes it on every push to `main` and every `v*` tag. Dependabot keeps the base image and the GitHub Actions up to date.

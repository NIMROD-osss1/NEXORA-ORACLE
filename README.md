# NEXORA ORACLE — PS4 Homebrew

This repository includes a browser prototype and an initial native PS4 SDL2 application shell.

## Build a PKG with GitHub Actions

1. Upload/merge these files into the repository, preserving their paths.
2. Open the **Actions** tab.
3. Select **NEXORA ORACLE - PS4 PKG** and choose **Run workflow**.
4. After a successful run, download the artifact **NEXORA-ORACLE-PS4-PKG**.

Expected package: `IV0000-NEXR00001_00-NEXORAORACLE0000.pkg`

## Current scope

The native screen is a graphical shell with basic controller navigation. It is not yet the completed Arabic encyclopedia. Arabic shaping, right-to-left text rendering, full data browsing, and testing on the target PS4 environment remain future work.

A successful CI build proves that the workflow generated a package artifact; it does not guarantee compatibility with every firmware or homebrew setup.

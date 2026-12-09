# Publishing

Extract the kit to a new folder. Run `bash /absolute/path/to/FRUIT-Advanced-Tanks-Repository/publish-draft.sh` to create a private repository and draft prerelease. The script validates the mod and checksums before committing. It refuses unexpected remotes and does not overwrite existing releases. Review ATTRIBUTION.md and resolve inherited asset permissions before making the repository public. After review:

```bash
gh repo edit FruitaBus/FRUIT-Advanced-Tanks --visibility public --accept-visibility-change-consequences
gh release edit v0.1.0 --repo FruitaBus/FRUIT-Advanced-Tanks --draft=false --prerelease --latest=false
```

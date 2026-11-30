import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import digest


class ConfigTests(unittest.TestCase):
    def test_dotenv_overrides_ini_and_then_environment_wins(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            ini = root / "digest.conf"
            ini.write_text(
                "[digest]\nSEMANTIC_RATIO = 0.2\n"
                "[llm]\nMODEL = ini-model\n",
                encoding="utf-8",
            )
            env = root / "digest.env"
            env.write_text(
                "SEMANTIC_RATIO=0.08\nLLM_MODEL=dotenv-model\n",
                encoding="utf-8",
            )
            cfg = digest.Config()
            parser = digest.configparser.ConfigParser()
            parser.read(ini)
            digest._ini(cfg, parser)
            digest._dotenv(cfg, env)
            with patch.dict(os.environ, {"LLM_MODEL": "environment-model"}):
                digest._environ(cfg)

            self.assertEqual(cfg.semantic_ratio, 0.08)
            self.assertEqual(cfg.llm_model, "environment-model")


class DigestTests(unittest.TestCase):
    def test_densify_archive_route_and_context(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / "context"
            corpus = root / "corpus"
            archive_dir = root / "archive"
            source.mkdir()
            source.joinpath("guide.md").write_text(
                "A Python guide explains routing and semantic indexing. "
                "It describes Python configuration and source mirroring. "
                "This final sentence contains a separate cooking recipe.",
                encoding="utf-8",
            )
            source.joinpath("recipe.txt").write_text(
                "A cooking recipe explains tomatoes and onions. "
                "It describes preparation and serving the meal.",
                encoding="utf-8",
            )
            cfg = digest.Config(
                source_root=source,
                corpus_root=corpus,
                archive_dir=archive_dir,
                lang="en",
                top_k_files=2,
                min_score=0.0,
                max_context_chars=1000,
            )

            manifest = digest.densify(cfg)
            self.assertIn("guide.md", manifest["files"])
            self.assertEqual(manifest["stats"]["processed"], 2)

            archive = digest.archive(cfg)
            self.assertTrue(archive.exists())

            router = digest.Router(cfg)
            selected = router.select("Python routing", top_k=2)
            self.assertTrue(selected)
            self.assertEqual(selected[0][0], "guide.md")
            context = router.load_context("Python routing")
            self.assertIn("guide.md", context)


class RegressionTests(unittest.TestCase):
    def _cfg(self, root: Path) -> digest.Config:
        source = root / "context"
        source.mkdir()
        source.joinpath("a.md").write_text(
            "Python routing selects relevant files for each query. "
            "The router scores digests with cosine similarity on terms. "
            "Context is then loaded from the original source files.",
            encoding="utf-8",
        )
        source.joinpath("b.md").write_text(
            "Cooking recipes describe tomatoes, onions and garlic slowly. "
            "Serving the meal requires warm plates and fresh bread.",
            encoding="utf-8",
        )
        return digest.Config(source_root=source, corpus_root=root / "corpus",
                             archive_dir=root / "archive", lang="en")

    def test_cached_entries_keep_metadata(self):
        with tempfile.TemporaryDirectory() as directory:
            cfg = self._cfg(Path(directory))
            first = digest.densify(cfg)
            second = digest.densify(cfg)
            self.assertEqual(second["files"]["a.md"]["status"], "cached")
            self.assertEqual(second["files"]["a.md"]["original_words"],
                             first["files"]["a.md"]["original_words"])

    def test_stale_digests_are_removed(self):
        with tempfile.TemporaryDirectory() as directory:
            cfg = self._cfg(Path(directory))
            digest.densify(cfg)
            (cfg.source_root / "b.md").unlink()
            manifest = digest.densify(cfg)
            self.assertEqual(manifest["stats"]["removed"], 1)
            self.assertFalse((cfg.corpus_root / "b.md.digest").exists())
            self.assertNotIn("b.md", manifest["files"])

    def test_base_url_accepts_scheme(self):
        self.assertEqual(digest._base_url("127.0.0.1:11434"),
                         "http://127.0.0.1:11434")
        self.assertEqual(digest._base_url("https://api.example.com/"),
                         "https://api.example.com")


if __name__ == "__main__":
    unittest.main()

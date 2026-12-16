"""Compile a standalone SWF with a Flex-compatible mxmlc and AIR APIs."""
from pathlib import Path
import argparse
import os
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def compile_swf(test=False):
    local = ROOT / ".tools"
    sdk = Path(os.getenv("AIR_HOME") or os.getenv("FLEX_HOME") or
               local / "package/lib/flex_sdk").resolve()
    java = (str(Path(os.environ["JAVA_HOME"]) / "bin/java") if "JAVA_HOME" in os.environ
            else shutil.which("java") or next(local.glob("zulu*/bin/java.exe"), None))
    compiler = sdk / "lib/mxmlc.jar"
    libs = sdk / "frameworks/libs"
    if not java or not compiler.is_file() or not (libs / "air/airglobal.swc").is_file():
        raise SystemExit("Set JAVA_HOME and AIR_HOME (or FLEX_HOME). See README.md.")
    out = ROOT / "build"
    out.mkdir(exist_ok=True)
    name = "TestGame" if test else "FallenStellar"
    args = [str(java), "-Dfile.encoding=UTF-8", f"-Dapplication.home={sdk}",
            "-jar", str(compiler), "-load-config=", "-theme=", "-library-path=",
            "-compiler.fonts.local-fonts-snapshot=", "-target-player=11.1", "-swf-version=14",
            "-source-path=src", f"-external-library-path={libs / 'air/airglobal.swc'}",
            "-static-link-runtime-shared-libraries=true", "-debug=false",
            "-default-background-color=0x101529", "-default-size=1080,680", "-default-frame-rate=30",
            "-output=" + str(out / (name + ".swf"))]
    if (libs / "core.swc").exists():
        args.append("-library-path+=" + str(libs / "core.swc"))
    args.extend(["-source-path+=tests", "tests/TestGame.as"] if test else ["src/Main.as"])
    result = subprocess.run(args, cwd=ROOT)
    if result.returncode:
        raise SystemExit(result.returncode)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--test", action="store_true", help="Build the AS3 tests instead of the game")
    compile_swf(parser.parse_args().test)

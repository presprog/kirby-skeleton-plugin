#!/usr/bin/env python3
"""Preview the identity of a new Kirby plugin or render its starter README."""

import argparse
import json
from pathlib import Path
import re
from string import Template

SLUG = r"[a-z0-9]+(?:-[a-z0-9]+)*"
PACKAGE = rf"{SLUG}/{SLUG}"
PHP_IDENTIFIER = r"[A-Za-z_][A-Za-z0-9_]*"
PHP_NAMESPACE = rf"{PHP_IDENTIFIER}(?:\\{PHP_IDENTIFIER})*"


def require_pattern(value, pattern, message):
    if re.fullmatch(pattern, value) is None:
        raise ValueError(message)
    return value


def single_line(value, label):
    value = value.strip()
    if not value or len(value.splitlines()) != 1:
        raise ValueError(f"{label} must be a non-empty single line.")
    return value


def derive_identity(args):
    package = require_pattern(args.package, PACKAGE, "Use a lowercase vendor/package name.")
    vendor, name = package.split("/")
    leaf = name.removeprefix("kirby-").removesuffix("-plugin")
    words = [word.capitalize() for word in leaf.split("-")]
    default_class = "".join(words)
    vendor_namespace = "PresProg" if vendor == "presprog" else "".join(
        word.capitalize() for word in vendor.split("-")
    )

    plugin_id = require_pattern(
        args.plugin_id if args.plugin_id is not None else f"{vendor}/{leaf}",
        PACKAGE,
        "The Kirby ID must be a lowercase vendor/plugin-name.",
    )
    installer_name = require_pattern(
        args.installer_name if args.installer_name is not None else leaf,
        SLUG,
        "Use a single lowercase kebab-case installer directory.",
    )
    namespace = require_pattern(
        args.namespace if args.namespace is not None else f"{vendor_namespace}\\{default_class}",
        PHP_NAMESPACE,
        "Choose a valid PHP namespace. A name starting with a number needs an override.",
    )
    class_name = require_pattern(
        args.class_name if args.class_name is not None else namespace.rsplit("\\", 1)[-1],
        PHP_IDENTIFIER,
        "Choose a valid PHP class name.",
    )

    default_title = " ".join(words)
    title = single_line(args.title if args.title is not None else default_title, "Title")
    description = single_line(
        args.description if args.description is not None else f"{title} for Kirby CMS",
        "Description",
    )
    return {
        "package": package,
        "plugin_id": plugin_id,
        "installer_name": installer_name,
        "namespace": namespace,
        "class_name": class_name,
        "class_file": f"classes/{class_name}.php",
        "title": title,
        "description": description,
    }


def render_readme(identity, args):
    template_path = Path(__file__).resolve().parents[1] / "assets" / "README.template.md"
    template = Template(template_path.read_text(encoding="utf-8"))
    summary = identity["description"]
    if not summary.endswith((".", "!", "?")):
        summary += "."
    return template.substitute(
        **identity,
        summary=summary,
        php_requirement=single_line(args.php_requirement, "PHP requirement"),
        kirby_requirement=single_line(args.kirby_requirement, "Kirby requirement"),
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package")
    parser.add_argument("--plugin-id")
    parser.add_argument("--installer-name")
    parser.add_argument("--namespace")
    parser.add_argument("--class-name")
    parser.add_argument("--title")
    parser.add_argument("--description")
    parser.add_argument("--format", choices=("json", "readme"), default="json")
    parser.add_argument("--php-requirement", default="^8.4")
    parser.add_argument("--kirby-requirement", default="Kirby 5 or 6")
    args = parser.parse_args()

    try:
        identity = derive_identity(args)
        if args.format == "readme":
            print(render_readme(identity, args), end="")
        else:
            print(json.dumps(identity, indent=2, ensure_ascii=False))
    except ValueError as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()

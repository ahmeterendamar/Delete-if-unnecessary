import re

# Keywords that mark comments to preserve when the option is enabled
PRESERVE_TAGS = ("TODO", "FIXME", "NOTE", "HACK")


def _should_preserve(comment_text, keep_todo, keep_docs):
    stripped = comment_text.lstrip()
    if keep_docs and (stripped.startswith("///") or stripped.startswith("/**") or stripped.startswith("/*!")):
        return True
    if keep_todo:
        upper_text = comment_text.upper()
        if any(re.search(rf"\b{tag}\b", upper_text) for tag in PRESERVE_TAGS):
            return True
    return False


def _collapse_empty_lines(text):
    lines = text.splitlines()
    result = []
    empty_count = 0

    for line in lines:
        if line.strip() == "":
            empty_count += 1
            if empty_count <= 1:
                result.append("")
        else:
            empty_count = 0
            result.append(line.rstrip())

    # Remove leading and trailing blank lines
    while result and result[0] == "":
        result.pop(0)
    while result and result[-1] == "":
        result.pop()

    return "\n".join(result)


def clean_code(
    code,
    remove_single_line=True,
    remove_multi_line=True,
    keep_todo=True,
    keep_docs=True,
    collapse_blank_lines=True,
):
    if not code:
        return ""

    out = []
    i = 0
    n = len(code)
    in_string = None  # Holds active quote character: ', ", or `
    escape = False

    while i < n:
        ch = code[i]
        nxt = code[i + 1] if i + 1 < n else ""

        # Track string literals so comments inside quotes are never removed
        if in_string is not None:
            out.append(ch)
            if escape:
                escape = False
            elif ch == "\\":
                escape = True
            elif ch == in_string:
                in_string = None
            i += 1
            continue

        # Enter string literal
        if ch in ("'", '"', "`"):
            in_string = ch
            out.append(ch)
            i += 1
            continue

        # Multi-line block comment: /* ... */
        if ch == "/" and nxt == "*" and remove_multi_line:
            end = code.find("*/", i + 2)
            comment_end = n if end == -1 else end + 2
            comment_block = code[i:comment_end]

            if _should_preserve(comment_block, keep_todo, keep_docs):
                out.append(comment_block)
            i = comment_end
            continue

        # Single-line slash comment: // ...
        if ch == "/" and nxt == "/" and remove_single_line:
            end = code.find("\n", i)
            comment_end = n if end == -1 else end
            comment_line = code[i:comment_end]

            if _should_preserve(comment_line, keep_todo, keep_docs):
                out.append(comment_line)
            i = comment_end
            continue

        # Single-line hash comment: # ... (Python, Shell, YAML, etc.)
        if ch == "#" and remove_single_line:
            end = code.find("\n", i)
            comment_end = n if end == -1 else end
            comment_line = code[i:comment_end]

            if _should_preserve(comment_line, keep_todo, keep_docs):
                out.append(comment_line)
            i = comment_end
            continue

        out.append(ch)
        i += 1

    cleaned = "".join(out)

    # Trim trailing spaces on lines that only had a comment removed
    cleaned = "\n".join(line.rstrip() for line in cleaned.splitlines())

    if collapse_blank_lines:
        cleaned = _collapse_empty_lines(cleaned)

    return cleaned

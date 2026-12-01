# NCCS Task 02 — Nuclei Scanning Workflow

## Project Overview

This project demonstrates custom vulnerability detection using ProjectDiscovery Nuclei and an automated HTTP reconnaissance-to-scanning workflow.

The practical implementation uses an isolated localhost Docker lab.

## Custom Nuclei Templates

1. **Exposed phpMyAdmin Panel:** Detects an accessible phpMyAdmin login interface.
2. **Log4j Version Detection:** Identifies exposed Log4j Core Maven metadata containing versions in the configured CVE-2021-44228 detection range.
3. **Java Stack Trace Disclosure:** Detects exposed Java exception messages and stack-trace references.

A separate negative-test template is included for the Java stack-trace detection.

## Tools Used

- Nuclei v3.11.1
- httpx v1.12.0
- Subfinder v2.17.0
- Docker
- jq
- Ubuntu Linux

## Workflow

```text
Local Targets
     |
     v
    httpx
     |
     v
   Nuclei
     |
     v
 JSONL Results
     |
     v
  jq Summary
```

Run the automated workflow:

```bash
./run-workflow.sh
```

## Lab Services

| Service | Local Address |
|---|---|
| phpMyAdmin | http://127.0.0.1:8081 |
| Log4j metadata lab | http://127.0.0.1:8082 |
| Java error disclosure lab | http://127.0.0.1:8083 |

## Results

The final combined scan produced three findings:

- Exposed phpMyAdmin login interface
- Log4j version metadata identifying version 2.14.1
- Java stack-trace information disclosure

Results are available in `workflow-results.jsonl` and `findings-summary.txt`.

## Important Limitations

- Testing was restricted to locally hosted lab services.
- Log4j metadata detection does not prove runtime exploitability.
- External Subfinder enumeration was not performed because no authorized external domain was available.
- No credential guessing or exploitation was performed.

## Disclaimer

This project is intended for educational and authorized security-testing purposes only.

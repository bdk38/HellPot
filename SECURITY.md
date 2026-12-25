# Security Policy

HellPot Community (`bdk38/HellPot`) is a community-maintained fork of
[yunginnanet/HellPot](https://github.com/yunginnanet/HellPot). This policy
covers this repository, its releases (archives, Linux packages, and container
images), and the issues reported against them.

## Supported Versions

| Version | Supported |
| ------- | --------- |
| 0.7.x   | Yes. Fixes ship in a new 0.7.x patch release. |
| < 0.7   | No. |

The latest release on the [Releases page](https://github.com/bdk38/HellPot/releases)
is the recommended deployment target. Release archives and packages are
published with a `checksums.txt` (SHA-256) file so you can verify downloads.

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues,
pull requests, or discussions.**

Report privately using GitHub Private Vulnerability Reporting:

1. Open the [Security tab](https://github.com/bdk38/HellPot/security) of this
   repository.
2. Select **Report a vulnerability**.
3. Fill in the advisory form.

Direct link: <https://github.com/bdk38/HellPot/security/advisories/new>

If you cannot use GitHub Private Vulnerability Reporting, open a public issue
that only says you have a security report and asks for a private contact
channel. Do not include any details of the issue in that public message.

### What to include

A useful report includes:

- The HellPot version or commit, and how it was installed (archive, package,
  container image, or source build).
- The operating system, architecture, and relevant configuration (for example
  `catchall`, reverse proxy, or Unix socket settings).
- The affected component (HTTP handling, logging, configuration, packaging,
  container image, release pipeline, or a dependency).
- A clear description of the issue and its security impact.
- Steps to reproduce, ideally with a minimal proof of concept, plus any logs
  or debug output.
- Any known upstream advisory, CVE, or fix if the issue is in a dependency.
- Whether you would like credit, and the name you want credited.

Please remove secrets, credentials, and personal data from logs before sending
them.

### Proposed fixes

Please do not open a public pull request for a security fix before the issue
has been disclosed. Describe the proposed fix, or attach a patch, in the
private report instead. We will coordinate a private fix with you if needed.

## Scope

### In scope

Examples of issues we consider vulnerabilities:

- Reading, writing, or deleting files on the host through a request, such as
  path traversal or serving file contents instead of generated output.
- Remote code execution, crashes triggered by crafted requests, or memory
  safety problems.
- Denial of service against the HellPot host itself, such as unbounded
  memory, CPU, file descriptor, or disk (log) growth that the documented
  configuration limits (`performance.max_workers`, rate limits) do not
  contain.
- Log injection or log forging, such as a client inserting fake log lines or
  terminal escape sequences through a header, path, or user agent, or
  spoofing the logged client IP.
- Authentication, permission, or privilege problems in the packaged systemd
  unit, container image, or default configuration.
- Unix socket permission problems that let other local users reach or
  interfere with the socket.
- HellPot acting as an open proxy or relay, or otherwise being usable to send
  traffic to third parties.
- Responses or behavior that let a third party abuse a HellPot deployment
  against other systems, for example using it as a reflector or amplifier.
- Information leaks that expose host details, configuration, or secrets.
- Supply chain issues in the release process, published artifacts, checksums,
  or container images.
- Known vulnerabilities in dependencies or the Go toolchain that affect
  HellPot as shipped.

### Out of scope

The following are intended behavior or deployment choices, not
vulnerabilities:

- Serving endless or randomly generated content, keeping crawlers connected,
  and consuming the bandwidth, time, or resources of clients that request
  trap paths or ignore `robots.txt`. That is the purpose of HellPot.
- High outbound bandwidth or resource use on the client side caused by the
  tarpit.
- Clients being able to tell that a host runs a honeypot, unless the behavior
  also exposes host information or creates a separate security impact.
- Resource exhaustion caused by deploying without the documented limits, such
  as `performance.max_workers = 0` on a low-memory host, unless the limits
  fail to work as documented.
- Issues that require an attacker to already control the host, the
  configuration file, or the log directory.
- Vulnerabilities in third-party reverse proxies, container runtimes, or
  operating systems. Report those to their own maintainers.
- Reports from automated scanners with no demonstrated impact.

If you are not sure whether something is in scope, report it privately and we
will assess it.

## What to expect

We aim to follow these timelines, measured from the time we receive the
report:

| Step | Target |
| ---- | ------ |
| Acknowledge receipt | Within 3 business days |
| Initial triage and assessment | Within 7 business days |
| Status updates | At least every 14 days until resolution |
| Fix and coordinated disclosure | Within 90 days, sooner when possible |

If a report is declined, we will explain why. Timelines may be longer for
issues that depend on an upstream fix, and shorter for issues under active
exploitation.

## Disclosure policy

We follow coordinated vulnerability disclosure, consistent with ISO/IEC 29147
and ISO/IEC 30111:

- Please keep the report confidential until a fix is released or we agree on
  a disclosure date.
- We aim to release a fix and publish the advisory within 90 days of the
  report. If more time is needed, we will discuss an extension with you.
- If a vulnerability is being actively exploited, we may publish a fix and
  advisory sooner.
- Confirmed vulnerabilities are published as GitHub Security Advisories on
  this repository. We will request a CVE when one is appropriate.
- Release notes and the changelog will mention security fixes.

## Credit

We credit reporters in the published advisory and release notes, using the
name you choose, unless you prefer to remain anonymous.

## Safe harbor

We consider security research and vulnerability disclosure conducted in good
faith under this policy to be authorized. We will not pursue or support legal
action against researchers who:

- Make a good-faith effort to avoid privacy violations, data destruction, and
  disruption of services beyond what is needed to demonstrate the issue.
- Test only against their own deployments or deployments they have permission
  to test.
- Do not exploit an issue beyond what is needed to confirm it, and do not use
  it to access data that is not their own.
- Report the issue privately and give us reasonable time to fix it before
  disclosing it publicly.

This safe harbor applies only to this project. It does not authorize testing
against third-party systems, and it cannot bind third parties.

## Deployment guidance

These practices reduce the impact of a vulnerability:

- Run HellPot as an unprivileged user. The Linux packages ship a hardened
  systemd unit that uses `DynamicUser=yes`, and the container images run as
  the non-root user UID 65532.
- Keep the default loopback bind (`127.0.0.1`) or a Unix socket, and place
  HellPot behind a reverse proxy that sets `http.real_ip_header` and strips
  that header from incoming client requests.
- Set `performance.max_workers`, `performance.baseline_rate_kbps`, and
  `performance.max_total_kbps` to suit the host.
- Keep HellPot and its container base image up to date.

## Dependency maintenance

- Dependabot security updates and version updates are both enabled for Go
  modules and GitHub Actions. CodeQL code scanning, `gosec`, and
  `govulncheck` run in CI.
- `github.com/mitchellh/reflectwalk` and `github.com/mitchellh/copystructure`
  are archived upstream. HellPot uses maintained forks,
  [`bdk38/reflectwalk`](https://github.com/bdk38/reflectwalk) and
  [`bdk38/copystructure`](https://github.com/bdk38/copystructure), through
  `replace` directives in `go.mod`.

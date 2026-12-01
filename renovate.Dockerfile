#-------------------------
# renovate rebuild trigger
# Check:
# - https://www.python.org/downloads/
# - https://devguide.python.org/versions/#supported-versions
#-------------------------

# makes lint happy
FROM scratch

# EOL: 2027-10
# renovate: datasource=docker depName=python versioning=docker
ENV PYTHON_VERSION=3.11.18

# EOL: 2028-10
# renovate: datasource=docker depName=python versioning=docker
ENV PYTHON_VERSION=3.12.16

# EOL: 2029-10
# renovate: datasource=docker depName=python versioning=docker
ENV PYTHON_VERSION=3.13.18

# EOL: 2030-10
# renovate: datasource=docker depName=python versioning=docker
ENV PYTHON_VERSION=3.14.10

# EOL: 2031-10
# renovate: datasource=docker depName=python versioning=docker
ENV PYTHON_VERSION=3.15.2

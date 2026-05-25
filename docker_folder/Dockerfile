FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    graphviz \
    libgmp10 \
    unzip \
    locales \
    && rm -rf /var/lib/apt/lists/*

# Generate and configure the UTF-8 locale explicitly
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Install a compatible version of Maude (e.g., 3.3.1) to resolve the warning
RUN curl -sSL "https://github.com/maude-lang/Maude/releases/download/Maude3.5.1/Maude-3.5.1-linux-x86_64.zip" -o maude.zip \
    && unzip maude.zip -d /usr/local/bin/ \
    && rm maude.zip

RUN curl -sSL "https://github.com/tamarin-prover/tamarin-prover/releases/download/1.12.0/tamarin-prover-1.12.0-linux64-ubuntu.tar.gz" \
        | tar -xz -C /usr/local/bin/

WORKDIR /home/tamarin
COPY . .
RUN mkdir -p ./outputs 

ENTRYPOINT ["/bin/bash", "-c"]

CMD ["tamarin-prover --prove --heuristic=S +RTS -N64 -M500G -RTS pairing_as_authentication_XNC_Init_Resp_Retry.spthy --output=./outputs/output.spthy 1>./outputs/log.txt 2>./outputs/errors.txt"]
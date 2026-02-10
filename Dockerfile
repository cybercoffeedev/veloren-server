FROM rust:slim AS build
RUN apt update && apt install -y git git-lfs pkg-config mold build-essential && \
    rm -rf /var/lib/apt/lists/*

ARG PROJECTNAME=server-cli

WORKDIR /source
RUN git clone https://gitlab.com/veloren/veloren.git --branch=weekly --depth=1 .
RUN cargo build --bin veloren-server-cli --release

FROM debian:stable-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    librust-backtrace+serde-dev \
    iproute2 \
    net-tools \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
COPY --from=build /source/target/release/veloren-server-cli ./veloren-server-cli
COPY --from=build /source/assets/common ./assets/common
COPY --from=build /source/assets/server ./assets/server
COPY --from=build /source/assets/world ./assets/world

ENV RUST_BACKTRACE=full
RUN chmod +x ./veloren-server-cli

ENTRYPOINT [ "./veloren-server-cli" ]
FROM debian:12
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y locales && \
    rm -r /var/lib/apt/lists/* && \
    sed -i -e 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && \
    dpkg-reconfigure --frontend=noninteractive locales && \
    apt update && apt install -y libgomp1 build-essential wget procps unzip

RUN wget https://packages.microsoft.com/config/debian/12/packages-microsoft-prod.deb -O packages-microsoft-prod.deb && \
    dpkg -i packages-microsoft-prod.deb && \
    rm packages-microsoft-prod.deb && \
    apt-get update && apt-get install -y dotnet-sdk-8.0 && rm -r /var/lib/apt/lists/*

ARG DIANN_VERSION=2.2.0
RUN mkdir /temp
COPY DIA-NN-$DIANN_VERSION-Academia-Linux.zip /temp

RUN cd /temp && \
    unzip DIA-NN-$DIANN_VERSION-Academia-Linux.zip && \
    mv diann-$DIANN_VERSION / && \
    cd / && rm -rf /temp && \
    chmod -R 775 /diann-$DIANN_VERSION && \
    ln -s /diann-$DIANN_VERSION/diann-linux /usr/local/bin/diann && \
    apt-get purge -y unzip wget && apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN echo '#!/usr/bin/env bash\n\nset -e\n\nexec "$@"' > /usr/local/bin/entrypoint.sh && \
    chmod 755 /usr/local/bin/entrypoint.sh

WORKDIR /data

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD []

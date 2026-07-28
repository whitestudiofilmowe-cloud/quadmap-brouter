FROM eclipse-temurin:21-jre-alpine

RUN apk add --no-cache curl unzip

ARG BROUTER_VERSION=1.7.10
ENV BROUTER_VERSION=${BROUTER_VERSION}
ENV BROUTER_PORT=17777
ENV BROUTER_MAXTHREADS=4
ENV BROUTER_MAXRUNNINGTIME=180

RUN curl -sL "https://github.com/abrensch/brouter/releases/download/v${BROUTER_VERSION}/brouter-${BROUTER_VERSION}.zip" \
      -o /tmp/brouter.zip \
    && unzip -q /tmp/brouter.zip -d /tmp/brouter-dist \
    && mv /tmp/brouter-dist/brouter-${BROUTER_VERSION} /brouter \
    && rm -rf /tmp/brouter.zip /tmp/brouter-dist

WORKDIR /brouter

RUN mkdir -p /brouter/segments4 /brouter/customprofiles

# Profile ATV wgrane do obrazu — aktualizacja = rebuild
COPY custom-profiles/*.brf /brouter/profiles2/

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 17777

ENTRYPOINT ["/entrypoint.sh"]

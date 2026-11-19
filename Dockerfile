FROM golang:1.23-alpine AS build
WORKDIR /src
COPY . .
RUN go build -o /out/stewards-fixture .

FROM alpine:3.20
COPY --from=build /out/stewards-fixture /usr/local/bin/stewards-fixture
ENTRYPOINT ["stewards-fixture"]

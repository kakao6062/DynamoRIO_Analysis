FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y build-essential clang libclang-dev wget cmake

RUN useradd -ms /bin/bash dynamouser
WORKDIR /home/dynamouser

RUN wget https://github.com/DynamoRIO/dynamorio/releases/download/release_11.3.0-1/DynamoRIO-Linux-11.3.0.tar.gz && \
    tar -xzvf DynamoRIO-Linux-11.3.0.tar.gz && \
    mv DynamoRIO-Linux-11.3.0-1 DynamoRIO
ENV DYNAMORIO_HOME=/home/dynamouser/DynamoRIO
COPY ./src /home/dynamouser/src

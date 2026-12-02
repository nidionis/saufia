#!/usr/bin/bash

SRC=$1
SRC_DIR=${SRC%/*}
FILE=${SRC##*/}
TARGET=$SRC_DIR/$CONSOLID_DIR/$FILE

mkdir -f $TARGET
$RUN @summarizer $SRC > $TARGET


#!/usr/bin/env python
# -*- coding: utf-8 -*-
import re
import resources
import os
import sys
import locale
from libs.ustr import ustr

try:
    from PyQt5.QtCore import *
except ImportError:
    if sys.version_info.major >= 3:
        import sip
        sip.setapi('QVariant', 2)
    from PyQt4.QtCore import *

DEFAULT_LOCALE = locale.getlocale()[0] if locale.getlocale() and len(locale.getlocale()) > 0 else os.getenv('LANG')

class StringBundle:

    __create_key = object()
    __instance = None
    __current_locale = DEFAULT_LOCALE

    def __init__(self, create_key, localeStr):
        assert(create_key == StringBundle.__create_key), "StringBundle must be created using StringBundle.getBundle"
        self.idToMessage = {}
        paths = self.__createLookupFallbackList(localeStr)
        for path in paths:
            self.__loadBundle(path)

    @classmethod
    def getBundle(cls, localeStr=None):
        if localeStr is None:
            localeStr = cls.__current_locale
        bundle = StringBundle(cls.__create_key, localeStr)
        cls.__instance = bundle
        return bundle

    @classmethod
    def setLocale(cls, localeStr):
        cls.__current_locale = localeStr
        return cls.getBundle(localeStr)

    @classmethod
    def getCurrentLocale(cls):
        return cls.__current_locale

    def getString(self, stringId):
        if stringId in self.idToMessage:
            return self.idToMessage[stringId]
        else:
            # Define essential fallback strings to prevent crashes
            fallbacks = {
                'attention': 'Attention',
                'unsavedChanges': 'You have unsaved changes, proceed anyway?'
            }
            if stringId in fallbacks:
                print(f"Warning: Missing string '{stringId}', using fallback.")
                return fallbacks[stringId]
            assert False, "Missing string id : " + stringId

    def __createLookupFallbackList(self, localeStr):
        resultPaths = []
        basePath = ":/strings"
        resultPaths.append(basePath)
        if localeStr is not None:
            # Don't follow standard BCP47. Simple fallback
            tags = re.split('[^a-zA-Z]', localeStr)
            for tag in tags:
                lastPath = resultPaths[-1]
                resultPaths.append(lastPath + '-' + tag)

        return resultPaths

    def __loadBundle(self, path):
        PROP_SEPERATOR = '='
        f = QFile(path)
        if f.exists():
            if f.open(QIODevice.ReadOnly | QFile.Text):
                text = QTextStream(f)
                text.setCodec("UTF-8")
                while not text.atEnd():
                    line = ustr(text.readLine())
                    if line and not line.startswith('#'):
                        # Handle lines with multiple '=' signs correctly
                        if PROP_SEPERATOR in line:
                            key, value = line.split(PROP_SEPERATOR, 1)  # Split only on first '='
                            key = key.strip()
                            value = value.strip().strip('"')
                            self.idToMessage[key] = value
                f.close()
            else:
                print(f"Failed to open file: {path}")
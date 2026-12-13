package com.procsctools.lebarbook

import androidx.core.content.FileProvider

/** Dedicated FileProvider subclass to prevent manifest collisions across plugins. */
class ApkFileProvider : FileProvider()

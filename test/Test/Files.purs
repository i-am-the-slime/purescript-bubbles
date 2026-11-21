module Test.Files (tempDir) where

import Effect (Effect)

-- | A fresh directory with these files in it; a `/` in a name makes the directories on the way.
foreign import tempDir :: Array String -> Effect String

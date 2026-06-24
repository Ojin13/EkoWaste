### /app folder
This folder contains the core structures of the application.
Unlike the /common folder, this folder's classes and widgets are not meant to be reused across
the application - there should always be only one instance of classes/widgets from this folder.
The only exception to this rule are the widgets that are reused in some other core widget from
this folder, but not in any other part of the application - for example OffstageNavigator.

For example, there should always be only one instance of AppRoot widget, which is why it is
placed in the /app folder and not in the /common folder.
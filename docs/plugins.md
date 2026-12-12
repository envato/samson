# Plugins

Plugins keep the core of samson clean. 

They are rails engines that can use [supported hooks](https://github.com/zendesk/samson/blob/master/lib/samson/hooks.rb#L7-L67)
to add custom logic / UI and decorators to enhance supported models/controllers (without eager loading them in development).

Available plugins:

 - [ENV var management](https://github.com/zendesk/samson/tree/master/plugins/env)
 - [Github](https://github.com/zendesk/samson/tree/master/plugins/github)
 - [Hipchat notification](https://github.com/listia/samson_hipchat)
 - [Release Number From CI](https://github.com/redbubble/samson-release-number-from-ci)
 - [Rollbar error reporting](https://github.com/zendesk/samson/tree/master/plugins/rollbar)
 - [Slack notifications](https://github.com/zendesk/samson/tree/master/plugins/slack_webhooks)
 - Add yours here!

To create your own plugin run:
```
rails generate plugin MyCoolNewPlugin
```

## Enabling Plugins

The `PLUGINS` environment variable decides which plugins are enabled.

Use a comma-separated list:

`PLUGINS="github,env,slack_webhooks"`

To enable all plugins, use "all":

`PLUGINS="all"`

To disable selected plugins, use "all", and a comma-separated list of plugins, with a minus sign in front of each:

`PLUGINS="all,-github,-slack_webhooks"`

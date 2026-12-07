<img src="https://github.com/zendesk/samson/raw/master/app/assets/images/logo_light.png" width=400/>

Samson is a web interface for deployments. It is currently in maintenance mode (defect fixes, but no new features).

### Deployment Workflow

Create a project and 1 or more stages (staging/production etc),
then selects a version and start the deploy.

Samson will:
 - clone git repository
 - execute commands associated with the stage (or execute API calls for kubernetes)
 - stream deploy output to everybody who wants to watch
 - persist deploy output for future review

#### Requirements

* MySQL, Postgresql, or SQLite
* Ruby (see .ruby-version)
* Git (>= 1.7.2)

### Documentation

* [Getting started](/docs/setup.md)
* [Basic Components](/docs/components.md)
* [Permissions](/docs/permissions.md)
* [Continuous Integration](/docs/ci.md)
* [Extra features](/docs/extra_features.md)
* [Plugins](/docs/plugins.md)
* [Statistics](/docs/stats.md)
* [API](/docs/api.md)

### License

Use of this software is subject to important terms and conditions as set forth in the [LICENSE](LICENSE) file

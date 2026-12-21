# Architecture

How the parts of a system are put together.

## Focus on plug-and-play ports

Focus on a plug-and-play architecture: use ports where it makes sense, so that what is plugged into them can be replaced if needed.

A port makes sense at the edges: use one for anything outside your own code that could be replaced, such as a database, a payment provider, an outside API or file storage. Code inside the project calls other code in the project directly by default. An interface there is fine where [SOLID](design-principles.md#focus-on-solid) calls for one, but it is not a port.

- **Port:** an interface that your code owns and depends on, and that says what your code needs from something outside it.
- **Adapter:** a replaceable implementation that plugs into a port, such as one for a particular service.

This is commonly called ports and adapters, or hexagonal architecture. It applies the dependency inversion principle from [Focus on SOLID](design-principles.md#focus-on-solid): the port is the abstraction, and an adapter is a detail behind it.

When something plugged into a port has to be replaced, another adapter takes its place and the code that uses the port stays as it is. Your own code can be changed directly, so a port there would mostly be one more interface to read and maintain.

In the good version, one line chooses the adapter. Replacing `DiskFileStorage` with `CloudFileStorage` there leaves `ReportArchive` unchanged. In the bad version, moving to other storage means changing `ReportArchive` itself.

Good:

```text
interface FileStorage
    save(name, content)

class DiskFileStorage implements FileStorage
    save(name, content)
        // write the file to the local disk

class CloudFileStorage implements FileStorage
    save(name, content)
        // upload the file to the cloud provider

class ReportArchive
    constructor(storage: FileStorage)
        this.storage = storage

    add(report)
        this.storage.save(report.name, report.content)

storage = new DiskFileStorage()
archive = new ReportArchive(storage)
```

Bad:

```text
class ReportArchive
    add(report)
        write_to_disk("/reports/" + report.name, report.content)

archive = new ReportArchive()
```

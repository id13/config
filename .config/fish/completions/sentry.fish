# fish completion for sentry
# Auto-generated from command definitions

# Disable file completion by default; `__complete` lists paths for the
# arguments that take them
complete -c sentry -f

# Succeed when the token being completed is the subcommand of one of the
# groups given as arguments
function __sentry_group
  set -l tokens (commandline -opc)
  test (count $tokens) -eq 2
  and not string match -q -- '-*' (commandline -ct)
  and contains -- $tokens[2] $argv
end

# Flags, flag values, positionals, and nested subcommands
function __sentry_complete_dynamic
  # commandline -opc: the tokens before the cursor, unescaped
  # commandline -ct: the token being completed, as typed
  set -l preceding (commandline -opc)
  # Quote $current so an empty partial (TAB after space) is passed as ""
  # instead of being silently dropped by fish's empty-list expansion.
  set -l current (commandline -ct | string unescape)
  sentry __complete $preceding[2..] "$current" 2>/dev/null
end

# Top-level commands
complete -c sentry -n "__fish_use_subcommand" -a "alert" -d "Manage Sentry alert rules"
complete -c sentry -n "__fish_use_subcommand" -a "attribute" -d "Explore span, log, and metric attributes"
complete -c sentry -n "__fish_use_subcommand" -a "auth" -d "Authenticate with Sentry"
complete -c sentry -n "__fish_use_subcommand" -a "build" -d "Manage mobile build artifacts"
complete -c sentry -n "__fish_use_subcommand" -a "cli" -d "CLI-related commands"
complete -c sentry -n "__fish_use_subcommand" -a "code-mappings" -d "Manage code mappings for stack trace linking"
complete -c sentry -n "__fish_use_subcommand" -a "agent-conversation" -d "List and view agent conversations"
complete -c sentry -n "__fish_use_subcommand" -a "dart-symbol-map" -d "Work with Dart/Flutter symbol maps"
complete -c sentry -n "__fish_use_subcommand" -a "debug-files" -d "Work with debug information files"
complete -c sentry -n "__fish_use_subcommand" -a "dashboard" -d "Manage Sentry dashboards"
complete -c sentry -n "__fish_use_subcommand" -a "docs" -d "Search and query current Sentry documentation"
complete -c sentry -n "__fish_use_subcommand" -a "dsn" -d "Find Sentry DSNs"
complete -c sentry -n "__fish_use_subcommand" -a "org" -d "Work with Sentry organizations"
complete -c sentry -n "__fish_use_subcommand" -a "platform" -d "List valid Sentry platform identifiers"
complete -c sentry -n "__fish_use_subcommand" -a "project" -d "Work with Sentry projects"
complete -c sentry -n "__fish_use_subcommand" -a "proguard" -d "Work with ProGuard/R8 mapping files"
complete -c sentry -n "__fish_use_subcommand" -a "react-native" -d "Upload React Native sourcemaps from build steps"
complete -c sentry -n "__fish_use_subcommand" -a "replay" -d "Search and inspect Session Replays"
complete -c sentry -n "__fish_use_subcommand" -a "release" -d "Work with Sentry releases"
complete -c sentry -n "__fish_use_subcommand" -a "repo" -d "Work with Sentry repositories"
complete -c sentry -n "__fish_use_subcommand" -a "team" -d "Work with Sentry teams"
complete -c sentry -n "__fish_use_subcommand" -a "token" -d "Manage org auth tokens"
complete -c sentry -n "__fish_use_subcommand" -a "integration" -d "Work with Sentry integrations"
complete -c sentry -n "__fish_use_subcommand" -a "issue" -d "Manage Sentry issues"
complete -c sentry -n "__fish_use_subcommand" -a "event" -d "View, list, and send Sentry events"
complete -c sentry -n "__fish_use_subcommand" -a "feedback" -d "Manage User Feedback"
complete -c sentry -n "__fish_use_subcommand" -a "log" -d "View Sentry logs"
complete -c sentry -n "__fish_use_subcommand" -a "monitor" -d "Work with Sentry cron monitors"
complete -c sentry -n "__fish_use_subcommand" -a "snapshots" -d "Manage and compare snapshots"
complete -c sentry -n "__fish_use_subcommand" -a "sourcemap" -d "Manage sourcemaps"
complete -c sentry -n "__fish_use_subcommand" -a "span" -d "List and view spans in projects or traces"
complete -c sentry -n "__fish_use_subcommand" -a "status" -d "Check Sentry service status"
complete -c sentry -n "__fish_use_subcommand" -a "trace" -d "View distributed traces"
complete -c sentry -n "__fish_use_subcommand" -a "trial" -d "Manage product trials"
complete -c sentry -n "__fish_use_subcommand" -a "local" -d "Sentry for local development"
complete -c sentry -n "__fish_use_subcommand" -a "help" -d "Display help for a command"
complete -c sentry -n "__fish_use_subcommand" -a "explore" -d "Query aggregate event data (Explore)"
complete -c sentry -n "__fish_use_subcommand" -a "mcp" -d "Start a local Sentry MCP server"
complete -c sentry -n "__fish_use_subcommand" -a "init" -d "Print instructions for a coding agent to set up Sentry"
complete -c sentry -n "__fish_use_subcommand" -a "info" -d "Print configuration and verify authentication"
complete -c sentry -n "__fish_use_subcommand" -a "api" -d "Make an authenticated API request"
complete -c sentry -n "__fish_use_subcommand" -a "schema" -d "Browse the Sentry API schema"
complete -c sentry -n "__fish_use_subcommand" -a "wasm-split" -d "Add build ids to WebAssembly modules and split out debug data"

# alert subcommands
complete -c sentry -n "__sentry_group alert" -a "issues" -d "Manage issue alert rules"
complete -c sentry -n "__sentry_group alert" -a "metrics" -d "Manage metric alert rules"

# attribute subcommands
complete -c sentry -n "__sentry_group attribute" -a "list" -d "List attribute keys for spans, logs, or metrics"

# auth subcommands
complete -c sentry -n "__sentry_group auth" -a "list" -d "List stored accounts"
complete -c sentry -n "__sentry_group auth" -a "login" -d "Authenticate with Sentry"
complete -c sentry -n "__sentry_group auth" -a "bootstrap" -d "Authenticate using a one-time setup code"
complete -c sentry -n "__sentry_group auth" -a "logout" -d "Log out of Sentry"
complete -c sentry -n "__sentry_group auth" -a "refresh" -d "Refresh your OAuth access token"
complete -c sentry -n "__sentry_group auth" -a "status" -d "View authentication status"
complete -c sentry -n "__sentry_group auth" -a "switch" -d "Switch the active account"
complete -c sentry -n "__sentry_group auth" -a "token" -d "Print the stored authentication token"
complete -c sentry -n "__sentry_group auth" -a "whoami" -d "Show the currently authenticated identity"

# build subcommands
complete -c sentry -n "__sentry_group build" -a "upload" -d "Upload builds to a project"
complete -c sentry -n "__sentry_group build" -a "download" -d "Download a build artifact"

# cli subcommands
complete -c sentry -n "__sentry_group cli" -a "completion" -d "Print the shell completion script"
complete -c sentry -n "__sentry_group cli" -a "defaults" -d "View and manage default settings"
complete -c sentry -n "__sentry_group cli" -a "feedback" -d "Send feedback about the CLI"
complete -c sentry -n "__sentry_group cli" -a "fix" -d "Diagnose and repair CLI database issues"
complete -c sentry -n "__sentry_group cli" -a "import" -d "Import settings from legacy .sentryclirc files"
complete -c sentry -n "__sentry_group cli" -a "setup" -d "Configure shell integration"
complete -c sentry -n "__sentry_group cli" -a "uninstall" -d "Uninstall Sentry CLI"
complete -c sentry -n "__sentry_group cli" -a "upgrade" -d "Update the Sentry CLI to the latest version"

# code-mappings subcommands
complete -c sentry -n "__sentry_group code-mappings" -a "upload" -d "Upload code mappings for stack trace linking"

# agent-conversation subcommands
complete -c sentry -n "__sentry_group agent-conversation" -a "list" -d "List recent agent conversations"
complete -c sentry -n "__sentry_group agent-conversation" -a "view" -d "View an agent conversation transcript"

# dart-symbol-map subcommands
complete -c sentry -n "__sentry_group dart-symbol-map" -a "upload" -d "Upload a Dart/Flutter symbol map to Sentry"

# debug-files subcommands
complete -c sentry -n "__sentry_group debug-files" -a "check" -d "Inspect a debug information file"
complete -c sentry -n "__sentry_group debug-files" -a "find" -d "Locate debug files for given debug identifiers"
complete -c sentry -n "__sentry_group debug-files" -a "upload" -d "Upload debug information files to Sentry"
complete -c sentry -n "__sentry_group debug-files" -a "print-sources" -d "List the source files a debug file references"
complete -c sentry -n "__sentry_group debug-files" -a "bundle-sources" -d "Bundle a debug file's source files for source context"
complete -c sentry -n "__sentry_group debug-files" -a "bundle-jvm" -d "Create a JVM source bundle for source context"

# dashboard subcommands
complete -c sentry -n "__sentry_group dashboard" -a "list" -d "List dashboards"
complete -c sentry -n "__sentry_group dashboard" -a "view" -d "View a dashboard"
complete -c sentry -n "__sentry_group dashboard" -a "create" -d "Create a dashboard"
complete -c sentry -n "__sentry_group dashboard" -a "widget" -d "Manage dashboard widgets"
complete -c sentry -n "__sentry_group dashboard" -a "revisions" -d "List dashboard revisions"
complete -c sentry -n "__sentry_group dashboard" -a "restore" -d "Restore a dashboard revision"

# docs subcommands
complete -c sentry -n "__sentry_group docs" -a "list" -d "Find Sentry documentation pages by keyword"
complete -c sentry -n "__sentry_group docs" -a "query" -d "Ask a cited question about Sentry documentation"

# dsn subcommands
complete -c sentry -n "__sentry_group dsn" -a "list" -d "List DSNs"

# org subcommands
complete -c sentry -n "__sentry_group org" -a "list" -d "List organizations"
complete -c sentry -n "__sentry_group org" -a "view" -d "View details of an organization"

# platform subcommands
complete -c sentry -n "__sentry_group platform" -a "list" -d "List all valid Sentry platform identifiers"

# project subcommands
complete -c sentry -n "__sentry_group project" -a "create" -d "Create one or more projects"
complete -c sentry -n "__sentry_group project" -a "delete" -d "Delete a project"
complete -c sentry -n "__sentry_group project" -a "list" -d "List projects"
complete -c sentry -n "__sentry_group project" -a "view" -d "View details of a project"

# proguard subcommands
complete -c sentry -n "__sentry_group proguard" -a "upload" -d "Upload ProGuard/R8 mapping files to Sentry"
complete -c sentry -n "__sentry_group proguard" -a "uuid" -d "Compute the UUID for a ProGuard mapping file"

# react-native subcommands
complete -c sentry -n "__sentry_group react-native" -a "gradle" -d "Upload a React Native bundle + sourcemap (Gradle build step)"
complete -c sentry -n "__sentry_group react-native" -a "xcode" -d "Upload React Native sourcemaps (Xcode build step)"

# replay subcommands
complete -c sentry -n "__sentry_group replay" -a "list" -d "List recent Session Replays"
complete -c sentry -n "__sentry_group replay" -a "view" -d "View a Session Replay"
complete -c sentry -n "__sentry_group replay" -a "download" -d "Download a Session Replay as rrweb JSON"

# release subcommands
complete -c sentry -n "__sentry_group release" -a "list" -d "List releases with adoption and health metrics"
complete -c sentry -n "__sentry_group release" -a "view" -d "View release details with health metrics"
complete -c sentry -n "__sentry_group release" -a "create" -d "Create a release"
complete -c sentry -n "__sentry_group release" -a "finalize" -d "Finalize a release"
complete -c sentry -n "__sentry_group release" -a "delete" -d "Delete a release"
complete -c sentry -n "__sentry_group release" -a "archive" -d "Archive a release"
complete -c sentry -n "__sentry_group release" -a "restore" -d "Restore an archived release"
complete -c sentry -n "__sentry_group release" -a "deploy" -d "Create a deploy for a release"
complete -c sentry -n "__sentry_group release" -a "deploys" -d "List deploys for a release"
complete -c sentry -n "__sentry_group release" -a "set-commits" -d "Set commits for a release"
complete -c sentry -n "__sentry_group release" -a "propose-version" -d "Propose a release version"

# repo subcommands
complete -c sentry -n "__sentry_group repo" -a "list" -d "List repositories"

# team subcommands
complete -c sentry -n "__sentry_group team" -a "list" -d "List teams"

# token subcommands
complete -c sentry -n "__sentry_group token" -a "list" -d "List org auth tokens"
complete -c sentry -n "__sentry_group token" -a "create" -d "Create an org auth token"
complete -c sentry -n "__sentry_group token" -a "delete" -d "Revoke an org auth token"

# integration subcommands
complete -c sentry -n "__sentry_group integration" -a "list" -d "List installed integrations"
complete -c sentry -n "__sentry_group integration" -a "delete" -d "Remove an installed integration"

# issue subcommands
complete -c sentry -n "__sentry_group issue" -a "list" -d "List issues in a project"
complete -c sentry -n "__sentry_group issue" -a "events" -d "List events for a specific issue"
complete -c sentry -n "__sentry_group issue" -a "tags" -d "Show the top values of an issue tag"
complete -c sentry -n "__sentry_group issue" -a "explain" -d "Analyze one or more issues using Seer AI"
complete -c sentry -n "__sentry_group issue" -a "plan" -d "Generate a solution plan using Seer AI"
complete -c sentry -n "__sentry_group issue" -a "view" -d "View details of one or more issues"
complete -c sentry -n "__sentry_group issue" -a "resolve" -d "Mark an issue as resolved"
complete -c sentry -n "__sentry_group issue" -a "unresolve" -d "Reopen a resolved issue"
complete -c sentry -n "__sentry_group issue" -a "archive" -d "Archive (ignore) an issue"
complete -c sentry -n "__sentry_group issue" -a "merge" -d "Merge 2+ issues into a single canonical group"
complete -c sentry -n "__sentry_group issue" -a "link" -d "Link an existing external issue"
complete -c sentry -n "__sentry_group issue" -a "unlink" -d "Unlink an external issue"

# event subcommands
complete -c sentry -n "__sentry_group event" -a "view" -d "View details of one or more events"
complete -c sentry -n "__sentry_group event" -a "list" -d "List events for an issue"
complete -c sentry -n "__sentry_group event" -a "send" -d "Send a Sentry event"
complete -c sentry -n "__sentry_group event" -a "analytics" -d "Analytics for events Sentry accepted and dropped"

# feedback subcommands
complete -c sentry -n "__sentry_group feedback" -a "list" -d "List and search User Feedback"
complete -c sentry -n "__sentry_group feedback" -a "view" -d "View a User Feedback item"
complete -c sentry -n "__sentry_group feedback" -a "resolve" -d "Mark User Feedback as resolved"
complete -c sentry -n "__sentry_group feedback" -a "unresolve" -d "Return User Feedback to the inbox"
complete -c sentry -n "__sentry_group feedback" -a "spam" -d "Mark User Feedback as spam"

# log subcommands
complete -c sentry -n "__sentry_group log" -a "list" -d "List logs from a project"
complete -c sentry -n "__sentry_group log" -a "tail" -d "Stream new logs from a project or trace"
complete -c sentry -n "__sentry_group log" -a "view" -d "View details of one or more log entries"

# monitor subcommands
complete -c sentry -n "__sentry_group monitor" -a "run" -d "Wrap a command with cron monitor check-ins"
complete -c sentry -n "__sentry_group monitor" -a "list" -d "List cron monitors"

# snapshots subcommands
complete -c sentry -n "__sentry_group snapshots" -a "diff" -d "Compare two directories of snapshot images"
complete -c sentry -n "__sentry_group snapshots" -a "download" -d "Download baseline snapshot images"
complete -c sentry -n "__sentry_group snapshots" -a "upload" -d "Upload snapshots to a project"

# sourcemap subcommands
complete -c sentry -n "__sentry_group sourcemap" -a "inject" -d "Inject debug IDs into JavaScript files and sourcemaps"
complete -c sentry -n "__sentry_group sourcemap" -a "upload" -d "Upload sourcemaps to Sentry"
complete -c sentry -n "__sentry_group sourcemap" -a "resolve" -d "Resolve and report sourcemap linkage for JavaScript files"

# span subcommands
complete -c sentry -n "__sentry_group span" -a "list" -d "List spans in a project or trace"
complete -c sentry -n "__sentry_group span" -a "view" -d "View details of specific spans"

# status subcommands
complete -c sentry -n "__sentry_group status" -a "show" -d "Show Sentry service status"

# trace subcommands
complete -c sentry -n "__sentry_group trace" -a "list" -d "List recent traces in a project"
complete -c sentry -n "__sentry_group trace" -a "view" -d "View details of a specific trace"
complete -c sentry -n "__sentry_group trace" -a "logs" -d "View logs associated with a trace"

# trial subcommands
complete -c sentry -n "__sentry_group trial" -a "list" -d "List product trials"
complete -c sentry -n "__sentry_group trial" -a "start" -d "Start a product trial"

# local subcommands
complete -c sentry -n "__sentry_group local" -a "daemon" -d "Manage the Local control plane"
complete -c sentry -n "__sentry_group local" -a "envelope" -d "Query Local envelopes"
complete -c sentry -n "__sentry_group local" -a "event" -d "Query Local decoded events"
complete -c sentry -n "__sentry_group local" -a "serve" -d "Start the local dev server and tail events"
complete -c sentry -n "__sentry_group local" -a "session" -d "Manage Local telemetry sessions"
complete -c sentry -n "__sentry_group local" -a "run" -d "Run a command with the local dev server enabled"

complete -c sentry -n "not __fish_use_subcommand; and not __sentry_group alert attribute auth build cli code-mappings agent-conversation dart-symbol-map debug-files dashboard docs dsn org platform project proguard react-native replay release repo team token integration issue event feedback log monitor snapshots sourcemap span status trace trial local" -a "(__sentry_complete_dynamic)"

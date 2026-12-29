node.reverse_merge!(
  claude_marketplace: {
    name: 's4ichi',
    repository: 's4ichi/dotfiles',
    plugins: ['s4ichi'], # install 対象。plugin を増やしたらここに追加
  },
)

home          = ENV['HOME']
mp_name       = node[:claude_marketplace][:name]
mp_repo       = node[:claude_marketplace][:repository]
markets_state = "#{home}/.claude/plugins/known_marketplaces.json"
plugins_state = "#{home}/.claude/plugins/installed_plugins.json"

github_registered = "grep -q '\"repo\": \"#{mp_repo}\"' '#{markets_state}'"

execute "HOME='#{home}' claude plugin marketplace remove '#{mp_name}'" do
  user node[:user]
  only_if "command -v claude && test -f '#{markets_state}' && grep -q '\"#{mp_name}\"' '#{markets_state}' && ! #{github_registered}"
end

execute "HOME='#{home}' claude plugin marketplace add '#{mp_repo}'" do
  user node[:user]
  only_if 'command -v claude'
  not_if "test -f '#{markets_state}' && #{github_registered}"
end

node[:claude_marketplace][:plugins].each do |plugin|
  execute "HOME='#{home}' claude plugin install '#{plugin}@#{mp_name}' --scope user" do
    user node[:user]
    only_if 'command -v claude'
    not_if "test -f '#{plugins_state}' && grep -q '#{plugin}@#{mp_name}' '#{plugins_state}'"
  end
end

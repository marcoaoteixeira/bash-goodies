# Start SSH Agent
#----------------------------

SSH_ENV="$HOME/.ssh/environment"

function ssh_agent_load_env() {
  test -f "${SSH_ENV}" && . "${SSH_ENV}" >| /dev/null;
}

function ssh_agent_start {
  echo "Initializing new SSH agent..."

  (umask 077; ssh-agent >| "${SSH_ENV}")
  . "${SSH_ENV}" >| /dev/null;
  
  echo "succeeded"
}

function ssh_agent_add {
  for key in ${HOME}/.ssh/*; do
    if grep -q PRIVATE "$key"; then
	  echo "Adding key...${key}"
      ssh-add "$key"
    fi
  done
}

ssh_agent_load_env

# ssh_agent_state:
# 0 = agent running w/ key
# 1 = agent w/o key
# 2 = agent not running
ssh_agent_state=$(ssh-add -l >| /dev/null 2>&1; echo $?)

if [ ! "$SSH_AUTH_SOCK" ] || [ $ssh_agent_state = 2 ]; then
    ssh_agent_start
    ssh_agent_add
elif [ "$SSH_AUTH_SOCK" ] && [ $ssh_agent_state = 1 ]; then
    ssh_agent_add
fi

unset SSH_ENV
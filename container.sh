# 1. Ensure the Apple container system service is running (only needed once per boot)
container system start

# 2. Make sure the local mount directory exists before running
mkdir -p "$(pwd)/ubuntu_root"

# 3. Start the detached Ubuntu container
container run -it -d \
  -e DEBIAN_FRONTEND=noninteractive \
  -e LC_ALL=C.UTF-8 \
  -e LANG=C.UTF-8 \
  -v "$(pwd)/ubuntu_root:/root" \
  --name ubuntu24_04 \
  ubuntu:noble

# 4. Install packages and configure locales
container exec ubuntu24_04 bash -c "apt update -y && apt upgrade -y && apt install -y vim git curl locales"
container exec ubuntu24_04 bash -c "sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen"

# 5. Archive and copy files into the container
(cd .. && tar czf tests_aarch64.tgz devsim_tests_linux_aarch64 && container cp tests_aarch64.tgz ubuntu24_04:/root/)

# 6. Configure git and extract the archive
container exec ubuntu24_04 bash -c "git config --global --add safe.directory /root/devsim_tests_linux_aarch64"
container exec ubuntu24_04 bash -c "cd /root && tar xvf tests_aarch64.tgz"

# 7. Open an interactive shell (replaces `docker attach`)
# container exec -it ubuntu24_04 bash
# container stop ubuntu24_04
# container rm ubuntu24_04

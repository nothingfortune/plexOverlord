

| sudo fdisk \-l |
| :---- |

# https://support.plex.tv/articles/235974187-enable-repository-updating-for-supported-linux-server-distributions/

# Server Configuration Checklist

https://pcpartpicker.com/list/cmZsrD

## Initial Setup

- [ ] Use LVM for all drives  
      - [ ] Do not configure with snap docker in setup  
- [ ] LVM mappings need to go to /media  
- [ ] Ubuntu server not minimal image

## Ubuntu Configuration

- [ ] Install mc  
- [ ] Install docker  
- [ ] Install docker-compose \- install from backup  
- [ ] [Install Plex](https://support.plex.tv/articles/200264746-quick-start-step-by-step-guides/) \- should do this via docker for ease of updating  
- [ ] [Run post installation steps](https://docs.docker.com/engine/install/linux-postinstall/)  
- [ ] Install docker compose  
- [ ] Follow post-installation instructions  
- [ ] Create and run docker-compose.yml based off listing below/github  
      - [ ] [Add library locs](https://forums.sonarr.tv/t/sonarr-import-failed-path-does-not-exist-or-is-not-accessible-by-sonarr/29794/4)  
            - [ ] /media/libraries/series  
            - [ ] /media/libraries/movies  
- [ ] Create docker user  
- [ ] Solidify ownership of docker dir  
      - [ ] Chmod root 777 \-R /media  
      - [ ] Chown root:root home/alex/docker dir  
- [ ] Install systemctl  
      - [ ] “sudo apt-get install systemd”  
- [ ] Install acl  
      - [ ] Configure docker permissions  
- [ ] Make storage dir /media/storage  
- [ ] [Enable port forwarding](https://linuxconfig.org/how-to-turn-on-off-ip-forwarding-in-linux) \- “sysctl \-w net.ipv4.ip\_forward=1”  
- [ ] [https://docs.docker.com/network/iptables/](https://docs.docker.com/network/iptables/) firewall rules  
      - [ ] sudo sysctl net.ipv4.conf.all.forwarding=1  
      - [ ] sudo iptables \-P FORWARD ACCEPT  
- [ ] Test to ensure containers are accessible

## Container Configuration

- [ ] ### **\*aar configurations**

      - [ ] Root folder \= final media libraries inside lvm  
      - [ ] Configure renaming  
      - [ ] Configure profiles  
      - [ ] Configure indexers  
            - [ ] Nzbplanet  
            - [ ] Nzbgeek  
      - [ ] Configure usenet providers  
            - [ ] Usenetserver  
            - [ ] frugalusenet  
      - [ ] Configure download clients  
            - [ ] Nzbget \- ensure API is configured  
      - [ ] Configure renaming of files  
      - [ ] Remote path mappings inside downloads clients\!\!\!  
            - [ ] Remote path: /media/libraries:/data/libraries/tv  
            - [ ] Remote path: /media/downloads:/data/libraries

- [ ] ### **NZBGet Configuration**

      - [ ] Paths \- MainDir /data/downloads  
      - [ ] News-servers  
            - [ ] Usenet server  
                  - [ ] Host: news.usenetserver.com  
                  - [ ] port: 443  
                  - [ ] username/pass  
                  - [ ] Connections 20  
            - [ ] FrugalUsenet	  
                  - [ ] Host: news.frugalusenet.com  
                  - [ ] Port: 563  
                  - [ ] username/pass  
                  - [ ] Connections: 20  
            - [ ] FrugalUsenet Bonus  
                  - [ ] Host: bonus.frugalusenet.com  
                  - [ ] Port: 443  
                  - [ ] Username/pass  
                  - [ ] Connections: 20  
      - [ ] Security  
            - [ ] ControlIP: 0.0.0.0  
            - [ ] SecurePort: 6791  
            - [ ] Authorized IP: 127.0.0.1  
            - [ ] DaemonUsername: alex  
            - [ ] UMask: 000  
      - [ ] Categories (temp location for downloads before picked up by \*aar, renamed and pushed to final location  
            - [ ] Movies  
                  - [ ] /data/downloads/movies  
            - [ ] TV  
                  - [ ] /data/downloads/tv  
            - [ ] Special  
                  - [ ] /data/downloads/special

      

## Network Configuration

### **Google Fiber Box**

Externally exposed router \- External traffic is routed here and then forwarded the internal router

- [ ] Wired Device \- Single Port 29482:32400 \- TCP  
      - [ ] This forwarded the externally exposed port of 29482, which plex expects, to the internally mapped 32400 for plex  
            - [ ] Advanced settings \- Ports \- MAC address is the router since network is double NAT

![][image1]

- [ ] Wired device \- Custom: Single Port 80:3579 \- TCP  
      - [ ] This maps all external traffic on port 80 to the internally mapped 3579 used by ombi

### **Internal Router**

This is the main router of the internal network. Traffic has to be port forwarded from the external network to the internal network.

- [ ] Port forwarding \- TCP \- to internal server ip address  
      - [ ] Plex \- Ports 32400:32400  
            - [ ] Ombi \- Port 3579:3579  
      - [ ] DDNS  
            - [ ] Server \- [www.asus.com](http://www.asus.com)  
            - [ ] Host Name: nothingfortune  
            - [ ] Free cert from let’s encrypt  
      - [ ] Static IP for local server IP inside local wlan

## Domain Name Configuration \- Cloudflare

- [ ] DNS Records  
      - [ ] A Record  
            - [ ] Name: nothingfortune.media  
            - [ ] Content: 136.32.79.146  
            - [ ] DNS Only  
            - [ ] TTL Auto  
      - [ ] CNAME  
            - [ ] Name: \*  
            - [ ] Content: nothingfortune.media  
            - [ ] DNS Only  
            - [ ] TTL: Auto  
      - [ ] CNAME: ombi  
            - [ ] Name: ombi  
            - [ ] Content: nothingfortune.asuscomm.com  
            - [ ] DNS Only  
            - [ ] TTL: Auto  
      - [ ] CNAME: plex  
            - [ ] Name: plex  
            - [ ] Content: nothingfortune.asuscomm.com  
            - [ ] DNS Only  
            - [ ] TTL: Auto

![][image2]

# Sources / References

* [https://www.smarthomebeginner.com/docker-media-server-2022/](https://www.smarthomebeginner.com/docker-media-server-2022/)  
* [https://github.com/htpcBeginner/](https://github.com/htpcBeginner/)  
* [https://www.smarthomebeginner.com/traefik-docker-compose-guide-2022/](https://www.smarthomebeginner.com/traefik-docker-compose-guide-2022/)  
* [https://github.com/htpcBeginner/docker-traefik/blob/master/docker-compose.yml](https://github.com/htpcBeginner/docker-traefik/blob/master/docker-compose.yml)  
* [https://docs.docker.com/network/bridge/](https://docs.docker.com/network/bridge/)  
* sudo docker-compose up \-d  
* ^docker inspect \<container\> | grep IPAddress  
* [https://stackoverflow.com/questions/24288616/permission-denied-on-accessing-host-directory-in-docker](https://stackoverflow.com/questions/24288616/permission-denied-on-accessing-host-directory-in-docker)  
* [https://web.archive.org/web/20190728100417/https://www.projectatomic.io/blog/2015/06/using-volumes-with-docker-can-cause-problems-with-selinux/](https://web.archive.org/web/20190728100417/https://www.projectatomic.io/blog/2015/06/using-volumes-with-docker-can-cause-problems-with-selinux/)  
* [https://www.howtogeek.com/devops/how-to-add-a-volume-to-an-existing-docker-container/\#:\~:text=But%2C%20if%20you%20do%20need,it%20with%20the%20new%20volume.\&text=Then%2C%20you%20can%20run%20the,image%20with%20the%20cloned%20one](https://www.howtogeek.com/devops/how-to-add-a-volume-to-an-existing-docker-container/#:~:text=But%2C%20if%20you%20do%20need,it%20with%20the%20new%20volume.&text=Then%2C%20you%20can%20run%20the,image%20with%20the%20cloned%20one)  
* [https://stackoverflow.com/questions/31448821/how-to-write-data-to-host-file-system-from-docker-container](https://stackoverflow.com/questions/31448821/how-to-write-data-to-host-file-system-from-docker-container)  
* [https://www.reddit.com/r/usenet/comments/fiz7cv/just\_moved\_to\_containers\_need\_some\_help\_with/](https://www.reddit.com/r/usenet/comments/fiz7cv/just_moved_to_containers_need_some_help_with/)  
* [https://p1ngouin.com/posts/how-to-manage-iptables-rules-with-ufw-and-docker](https://p1ngouin.com/posts/how-to-manage-iptables-rules-with-ufw-and-docker)  
* [https://linuxhint.com/docker\_volumes\_docker\_compose/](https://linuxhint.com/docker_volumes_docker_compose/)  
* [https://trash-guides.info/Downloaders/NZBGet/Paths-and-Categories/](https://trash-guides.info/Downloaders/NZBGet/Paths-and-Categories/)  
* [https://wiki.servarr.com/docker-guide](https://wiki.servarr.com/docker-guide)  
* [https://wiki.servarr.com/radarr/system\#downloads-in-root-folder](https://wiki.servarr.com/radarr/system#downloads-in-root-folder)  
* [https://github.com/bitnami/bitnami-docker-parse/issues/51](https://github.com/bitnami/bitnami-docker-parse/issues/51)  
* [https://trash-guides.info/Downloaders/NZBGet/Basic-Setup/](https://trash-guides.info/Downloaders/NZBGet/Basic-Setup/)  
* [https://forums.sonarr.tv/t/downloading-to-a-root-folder-error/28800/3](https://forums.sonarr.tv/t/downloading-to-a-root-folder-error/28800/3)  
* [https://brianli.com/how-to-update-plex-media-server-on-ubuntu/](https://brianli.com/how-to-update-plex-media-server-on-ubuntu/)  
* https://www.plex.tv/media-server-downloads/

# Adding Additional Drives to LVM

If the lvextend command outputs the message "on-line resizing required", it means that the file system on the logical volume needs to be resized as well. You can use the resize2fs command to resize the file system on the logical volume.

Here are the updated commands to add a new HDD with GPT partition table to an existing LVM volume group (/dev/mapper/vg0-lv--0) and resize the file system on the logical volume in Ubuntu:

1) Use the following command to check if the new HDD (sde) is detected:

sudo fdisk \-l

2) Use the following command to create a new partition table (GPT) on the new HDD (sde):

sudo parted /dev/sde mklabel gpt

3) Use the following command to create a new partition on the new HDD (sde):

sudo parted /dev/sde mkpart primary 0% 100%

This command creates a new partition that occupies the entire disk.

4) Use the following command to create a physical volume (PV) on the new partition:

sudo pvcreate /dev/sde1

5) Use the following command to add the new PV to the existing LVM volume group:

sudo vgextend vg0 /dev/sde1

6) Replace "vg0" with the name of your LVM volume group.

Use the following command to check if the new PV is added to the LVM volume group:

sudo vgdisplay vg0

7) Use the following command to extend the logical volume (LV) on the LVM:

sudo lvextend \-r \-l \+100%FREE /dev/mapper/vg0-lv--0

8) Replace "/dev/mapper/vg0-lv--0" with the name of the logical volume you want to extend.  
     
   The "-r" option tells the lvextend command to resize the file system on the logical volume as well.

# REQUIREMENTS FOR MEDIA SERVER DOCKER STACK

There are several requirements that must be satisfied before you can start building your docker media server. Let's take it one at a time.

1\. Setting up Host Operating Systems

Having a [Ubuntu](https://www.ubuntu.com/) or Debian system ready is a basic requirement of this guide. Windows and Mac users check out [Docker Desktop](https://www.docker.com/products/docker-desktop/).

At this point, the assumption is that you already have Ubuntu running. If not, check out previous [docker guide](https://www.smarthomebeginner.com/docker-home-media-server-2018-basic/?preview=true#Install_Ubuntu_Server).

2\. Install Docker on Ubuntu Server

Now we are all set to start building our *Docker media server*. First, we need to install Docker. This has been covered in detail in the posts below:

* [Install Docker and Docker Compose on Ubuntu 22.04 Jammy Jellyfish](https://www.smarthomebeginner.com/install-docker-on-ubuntu-22-04/#Install_Docker_on_Ubuntu_2204)  
* [Install Docker and Docker Compose on Ubuntu 20.04 Focal Fossa](https://www.smarthomebeginner.com/install-docker-on-ubuntu-20-04/#Install_Docker_on_Ubuntu_2004_LTS)

In addition, there is the [official Docker documentation](https://docs.docker.com/engine/install/).

But briefly the process involves adding the Docker official repo and installing **docker-ce**. Here are the 6 commands to run in sequence on Ubuntu 22.04 LTS and 20.04 LTS:

| 1 2 3 4 5 6 | sudo apt update sudo apt install apt-transport-https ca-certificates curl software-properties-common gnupg lsb-release curl \-fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg \--dearmor \-o /usr/share/keyrings/docker-archive-keyring.gpg echo "deb \[arch=$(dpkg \--print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg\] [https://download.docker.com/linux/ubuntu](https://download.docker.com/linux/ubuntu) $(lsb\_release \-cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list \> /dev/null sudo apt update sudo apt install docker-ce |
| :---- | :---- |

3\. Install Docker Compose on Ubuntu

Next, let us install Docker compose. This again has been covered in detail below:

* [Install Docker and Docker Compose on Ubuntu 22.04 Jammy Jellyfish](https://www.smarthomebeginner.com/install-docker-on-ubuntu-22-04/#Install_Docker-Compose_on_Ubuntu_2204)  
* [Install Docker and Docker Compose on Ubuntu 20.04 Focal Fossa](https://www.smarthomebeginner.com/install-docker-on-ubuntu-20-04/#Install_Docker-Compose_on_Ubuntu_2004)

Briefly, the steps involve downloading the [latest release of docker-compose](https://github.com/docker/compose/releases) to **/usr/local/bin/** and making it executable. The commands to follow in sequence are listed below:

| sudo curl \-L  https://github.com/docker/compose/releases/download/v2.13/docker-compose-\`uname \-s\`-\`uname \-m\` \-o /usr/local/bin/docker-compose sudo chmod \+x /usr/local/bin/docker-compose |
| :---- |

If correctly installed you should see the version number as output for this command: **docker-compose \--version**.

Proper DNS Records

![][image3]

If you choose to setup Nginx Proxy Manager, then in addition to having a private domain name, you will have to have correct DNS records with your domain registrar.

My DNS provider is Cloudflare. I recommend moving your DNS to Cloudflare, which is amazingly fast, and free (and I get no money to say this). \[**Must Read:** [Cloudflare Settings for Traefik Docker: DDNS, CNAMEs, & Tweaks](https://www.smarthomebeginner.com/cloudflare-settings-for-traefik-docker/)\]

![Cloudflare Dns Entries For Docker Media Server][image4]![][image5]Cloudflare Dns Entries For Docker Media Server  
On Cloudflare, you have to point your root domain (e.g. simpletechie.com) to your WAN IP (external IP provided by your ISP) using an A record, as shown above. Then, add either a wildcard CNAME (\*) or individual subdomains (portainer, nzbget, etc.), all pointing to your root domain (@ for the host), as shown above (this does not require a paid account).

**Note:** If you orange-cloud the DNS records on Cloudflare (i.e. Cloudflare proxy enabled) then you will not see the LetsEncrypt certificate when it is pulled. Since your service is behind Cloudflare proxy, you will see Cloudflare's SSL certificate. Therefore, during inital testing and setup I recommend leaving the proxy off (gray-cloud). After ensuring that proper LetsEncrypt certificates are pulled, you can enable Cloudflare proxy, following which you will only see Cloudflare's SSL certificates.  
6\. Cloudflare SSL Settings

If you have Cloudflare, you will also have to adjust Cloudflare's SSL settings to avoid indefinite redirects. Go to **SSL/TLS** settings for the domain and change **SSL** to **Full** as shown below.

![Cloudflare \&Quot;Full\&Quot; Ssl For Traefik 2 Docker Setup][image6]Cloudflare "Full" Ssl For Docker Reverse Proxy  
**Note:** You may have to wait for a few minutes for the DNS changes to propagate.  
7\. Port Forwarding for Reverse Proxy

Lastly, you need to [enable port forwarding on your router](https://www.smarthomebeginner.com/setup-port-forwarding-on-router/) or gateway.

Nginx Proxy Manager (and Traefik, if you decide to go with it instead) uses ports 80 and 443\. The traffic received on these ports from the internet must be forwarded to the internal/local IP address of the docker host running Nginx Proxy Manager. In this guide, we going to use **192.168.1.100** as the IP of the docker host.

Since everything else is going to be behind Nginx reverse proxy, no other ports need to be (and should be) forwarded.

# SETTING UP THE DOCKER ENVIRONMENT

The groundwork is done. We have the server, operating system, DNS records, and Docker in place. Let us start laying the foundation for us to start building our perfect media server Docker stack.

## 1\. Folders and Files

I have a specific folder structure I use for my setup, with everything I need to manage the server in one place. This is the base of all of my Docker guides and the GitHub repo.

![Docker Media Server Folder Structure][image7]Docker Media Server Folder Structure  
As you can see above, I have a **docker** folder in my home directory. This is the root Docker data folder. Let us call this **DOCKER ROOT FOLDER**. This will house all our docker related folders and files:

* **appdata** \- this folder will store the data for all our apps and services.  
* **docker-compose.yml** \- this is our template or configuration file for all our services. We will create this later in the guide.  
* **.env** \- to store credentials used by apps securely as variable names. This way I won't have to use real values in **docker-compose.yml** (for security). And, I can use the variable names in many places. Notice that the file is owned by root and permissions are set to 600\.

## 2\. Docker Root Folder Permissions

Assuming that you have created the files and folders listed above, let us set the right permissions for them. We will need **acl** for this. If it is not installed, install it using:

| 1 | sudo apt install acl |
| :---- | :---- |

Next, set the permission for **/home/alex/docker** folder as follows:

| 1 2 3 | sudo chmod 775 /home/alex/docker sudo setfacl \-Rdm g:docker:rwx /home/alex/docker sudo setfacl \-Rm g:docker:rwx /home/alex/docker |
| :---- | :---- |

The above commands provide access to the contents of the docker root folder (both existing and new stuff) to the docker group. Some may disagree with the liberal permissions above but again this is for home use and it is restrictive enough.

**Note:** After doing the above, you will notice a "+" at the end of permissions (e.g. drwxrwxr-x+) for docker root folder and its contents. This indicates that ACL is set for the folder/file.  
In my experience, this has addressed many permissions issues I have faced in the past due to containers not being able to access the contents of the docker root folder.

## 3\. Environmental Variables (.env) \+ Permissions

We are going to put some frequently used information in a common location and call them up as needed using variable names. This is what setting up environmental variables means in simple terms.

So if you haven't already created, create and set restrictive permissions for **.env** file. The dot in front is not a typo, it hides the file in directory listings. From inside **docker root folder:**

| 1 2 3 | touch .env sudo chown root:root .env sudo chmod 600 .env |
| :---- | :---- |

From now on, to edit the **.env** file you will have to be either logged in as **root** or elevate your privileges by using **sudo**. Let us now open the file for editing:

| 1 | sudo nano \~/docker/.env |
| :---- | :---- |

Add the following environmental variables to it:

| 1 2 3 4 5 6 | PUID=1000 PGID=1000 TZ="America/Chicago" USERDIR="/home/alex" DOCKERDIR="/home/alex/docker" DATADIR="/media/storage" |
| :---- | :---- |

**Replace/Configure:**

1. **PUID** and **PGID** \- the user ID and group ID of the linux user (alex), who we want to run the home server apps as. Both of these can be obtained using the **id** command as shown below.![User Id And Group Id][image8]User Id And Group Id  
   As in the above picture, we are going to use 1000 for both PUID and PGID.  
2. **TZ** \- the timezone that you want to set for your containers. Get your TZ from this [timezone database](https://en.wikipedia.org/wiki/List_of_tz_database_time_zones).  
3. **USERDIR** \- the path to the home folder of the current user (typically /home/USER).  
4. **DOCKERDIR** \- the docker root folder that will house all persitent data folders for docker apps. We created this in the steps above.  
5. **DATADIR** \- the data folder that store your media and other stuff. This could be an external drive or a network folder. \[**Read:** [Install and configure NFS server on Ubuntu for serving files](https://www.smarthomebeginner.com/install-configure-nfs-server-ubuntu/)\]

Save and exit nano (Ctrl X followed by Y and Enter).

These environmental variables will be referred to using **$VARIABLE\_NAME** throughout the docker-compose file. Their values will be automatically pulled from the environment file that we created/edited above.

As we go through this guide, we will continue to add more environmental variables to the **.env** file. You will find an example **.env** in my [GitHub repo](https://github.com/htpcBeginner/docker-traefik).

At any time, you can save and exit by pressing Ctrl \+ X \-\> y \-\> Enter and reopen for editing with the above nano command.

That's it, the basic prep work to build our docker home server is done.

## 4\. Docker and Docker Compose Usage

In the past, we have listed a few good [docker and docker compose commands](https://www.smarthomebeginner.com/install-docker-on-ubuntu-22-04/#Basic_Docker_and_Docker-Compose_Commands) to know. But I will expand on them here anyway.

Docker Baiscs

### **Starting Containers using Docker Compose**

This section is an intro to some of the commands you will use later in this guide. Running them at this point in the guide will throw errors. After adding compose options for each container (note that we have not added these yet), I recommend saving, exiting, and running the compose file using the following command to check if the container app starts correctly.

**Note:** If you are using the new [Docker Compose V2](https://docs.docker.com/compose/#compose-v2-and-the-new-docker-compose-command), which is installed as a docker plugin, then use **docker compose** (without hyphen) instead of **docker-compose**.

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml up \-d |
| :---- | :---- |

Replace **docker-compose.yml** with the actual name of the compose file (mine varies depending on the host).

The \-d option daemonizes it in the background. Without it, you will see real-time logs, which is another way of making sure no errors are thrown. Press Ctrl \+ C to exit out of the real-time logs.

Also notice we are using **sudo** in front because we chose not to add the user (alex) to docker group.

### **See Docker Containers**

At any time, you can check all the docker containers you have on your system (both running and stopped) using the following command:

| 1 | sudo docker ps \-a |
| :---- | :---- |

As an example here is a list of my containers for now. "STATUS" column shows whether a container is running (for how long) or exited. The last column shows the friendly name of the container.

![Docker List Of Containers][image9]Docker List Of Containers  
Check Docker Container Logs

If you want to check the logs while the container starts you can use the following command:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml logs |
| :---- | :---- |

Or,

| 1 | sudo docker logs |
| :---- | :---- |

In addition, you can also specify the name of the specific container at the end of the previous command if you want to see logs of a specific container. Here is a screenshot of the docker logs for my transmission-vpn container that was generated using the following command:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml logs transmission-vpn |
| :---- | :---- |

Finally, if you want to follow the logs in real-time (tailing), then use:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml logs transmission-vpn logs \-tf \--tail="50" |
| :---- | :---- |

This will show you the last 50 lines of the log, while following it in real-time.

![Docker Compose Logs For Containers][image10]Docker Compose Real-Time Logs For Containers  
At any time, you can exit from the real-time logs screen by pressing Ctrl \+ C.

Stopping / Restarting Containers using Docker Compose

To stop any running docker container, use the following command:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml stop CONTAINER-NAME |
| :---- | :---- |

Replace CONTAINER-NAME with the friendly name of the container. You can also replace stop with restart. To completely stop and remove containers, images, volumes, and networks (go back to how it was before running docker compose file), use the following command:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml down |
| :---- | :---- |

Docker Cleanup

Remember, one of the biggest benefits of Docker is that it is extremely hard to mess up your host operating system. So you can create and destroy containers at will. But over time leftover Docker images, containers, and volumes can take several GBs of space. So at any time you can run the following clean up scripts and re-run your docker-compose as described above.

| 1 2 3 | sudo docker system prune sudo docker image prune sudo docker volume prune |
| :---- | :---- |

These commands will remove any stray containers, volumes, and images that are not running or are not associated with any containers. Remember, even if you remove something that was needed you can always recreate them by just running the docker compose file.

### **BUILDING DOCKER MEDIA SERVER**

Finally, we are now ready to start building our media server with Docker. Let us look at docker-compose examples for a **comprehensive autonomous media server** setup.

Many of the container images used in this guide are developed and maintained by the guys at LinuxServer.io. Please show your appreciation by [supporting their work](https://www.linuxserver.io/donate).  
Start the Docker Compose File

NOTE from Beau  
\---  
version: "2.1"  
services:  
  plex:  
    image: lscr.io/linuxserver/plex:latest  
    container\_name: PLEX ← create a compose file for each container   
    network\_mode: host  
    Ports:  
      \- 127.0.0.1:80:80  
    environment:  
      \- PUID=1000  
      \- PGID=1000  
      \- VERSION=docker  
      \- PLEX\_CLAIM= \#optional  
    volumes:  
      \- /path/to/library:/config  
      \- /path/to/tvseries:/tv  
      \- /path/to/movies:/movies  
    restart: unless-stopped

**Note:** Blank spaces, indentation, and alignment are extremely important in YAML. So when typing or copy-pasting code, pay attention to spacing.

#### 1\. Define Docker Compose File Basics

Open the docker-compose.yml file:

| 1 | nano /home/alex/docker/docker-compose.yml |
| :---- | :---- |

Add the following line at the top:

| 1 | version: "3.9" |
| :---- | :---- |

It basically says we are going to use [Docker Compose file format](https://docs.docker.com/compose/compose-file/compose-file-v3/) 3.9.

#### 2\. Define Default Network

**Note:** Any line with \# in front is a comment and is ignored by Docker Compose.

| 1 2 3 4 5 6 7 8 9 10 11 12 13 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# NETWORKS \# You may customize the network subnet (192.168.89.0/24) below as you please. \# Docker Compose version 3.5 or higher required to define networks this way.   networks:   default:     driver: bridge   npm\_proxy:     name: npm\_proxy     driver: bridge     ipam:       config:         \- subnet: 192.168.89.0/24 |
| :---- | :---- |

We are defining two networks (**default** and **npm\_proxy**). All services behind Nginx Proxy Manager network will use IP addresses between 192.168.89.1 and 192.168.89.254.

In this basic guide, we will not be using Socket Proxy to protect the Docker socket. It is probably not needed for Docker homelab environment. But if you decide to expand and [use Docker Socket Proxy](https://www.smarthomebeginner.com/traefik-docker-security-best-practices/#9_Use_a_Docker_Socket_Proxy) later on, you will to add a **socket\_proxy** network as well.

#### 3\. Define Extension Fields

One of the main issues with docker compose is that we will be reusing code bits multiple times. This makes the compose file long. My compose files are over 1300 lines long. To eliminate repetitions, I recently implemented [Docker extension fields](https://docs.docker.com/compose/compose-file/compose-file-v3/#extension-fields).

The downside of extension fields is that it reduces readability of the compose file (can be confusing for beginners). So you will have to pay extra attention on the syntax.

Copy-paste the code block below after the network block.

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# EXTENSION FIELDS \# Helps eliminate repetition of sections \# More Info on how to use this: [https://github.com/htpcBeginner/docker-traefik/pull/228](https://github.com/htpcBeginner/docker-traefik/pull/228)   \# Common environment values x-environment: \&default-tz-puid-pgid   TZ: $TZ   PUID: $PUID   PGID: $PGID   \# Keys common to some of the core services that we always to automatically restart on failure x-common-keys-core: \&common-keys-core   networks:     \- npm\_proxy   security\_opt:     \- no-new-privileges:true   restart: always   \# Keys common to some of the dependent services/apps x-common-keys-apps: \&common-keys-apps   networks:     \- npm\_proxy   security\_opt:     \- no-new-privileges:true   restart: unless-stopped   \# Keys common to some of the services in media-services.txt x-common-keys-media: \&common-keys-media   networks:     \- npm\_proxy   security\_opt:     \- no-new-privileges:true   restart: "no" |
| :---- | :---- |

First, we are defining the variables $TZ, $PUID, and $PGID. So any service that requires these three variables as environmental variables (most LinuxServer.io images do) all we need to do is include **\<\<: \*default-tz-puid-pgid** under environment section of the service's compose (you will see this in action later).

Likewise, next we are defining the network (with a default network of **npm\_proxy**) and security options to be used with docker containers.

Then we are adding **restart** policy. Some services (e.g. Nginx Proxy Manager, Portainer) are core services and we want those to be restarted always, in case of failure or reboot. Some of them we do not restart when manually stopped by the user. And, then some others no automatic restart at all upon failure or reboot.

So for any service that requires always restart with standard network and security policies, all we need to do is to just include **\<\<: \*common-keys-core**.

**Note:** It is possible to make exceptions or overrides by redefining these within each docker service (you will see this in action later).  
So as I said before, loss of readability but fewer lines of code.

### **Start Adding Docker Media Server Containers**

Right below the extensions block, let us start adding our services/containers. First, begin by adding the following lines:

| 1 2 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# SERVICES services: |
| :---- | :---- |

Note that **\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# SERVICES** is ignored by Docker compose. With \# in the front, this line is basically a comment and a visual demarkation within our long docker-compose.yml file.  
Within **services:** we are going start adding the compose for our docker media server containers.

**Note:** Note that everything within services should indented by two blank spaces.  
Frontend Services

I call these frontend services because, they are in front of many of the apps in our docker media server. Let us begin by adding the line below (don't ignore the 2 blank spaces in the front) under the services block.

| \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# FRONTENDS  |
| :---- |

#### 1\. Nginx Proxy Manager \- Reverse Proxy with LetsEncrypt

As said before, a reverse proxy allows you to expose only ports 80 and 443 and still be able to access your self-hosted apps through a fully qualified domain name. Some even fetch LetsEncrypt SSL certificates. Nginx Proxy Manager is one of them.

We have already covered [reverse proxy and its benefits in detail](https://www.smarthomebeginner.com/traefik-docker-compose-guide-2022/#Traefik_Reverse_Proxy_Overview) in our Traefik guide.

Traefik vs Nginx Proxy Manager

*Compared to Traefik, Nginx proxy manager is very simple, has a very nice web interface, docker-only, LetsEncrypt capable, and offers multi-user support. For this reason, I have added Nginx Proxy Manager to this iteration of basic Docker server tutorial, even though a reverse proxy was not a part of my original docker basic guide.*

*![Nginx Proxy Manager][image11]*Nginx Proxy Manager  
First, let us add our proxy manager, which allows us to only expose ports 80 and 443 to the internet.

Nginx Proxy Manager Docker Compose

Here is the Nginx Proxy Manager docker-compose example to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 | \# Nginx Proxy Manager \- Reverse Proxy with LetsEncrypt npm:   \<\<: \*common-keys-core \# See EXTENSION FIELDS at the top   container\_name: nginx-proxy-manager   image: 'jc21/nginx-proxy-manager:latest'   \# For Static IP   networks:   \# For Static IP     npm\_proxy:       ipv4\_address: 192.168.89.254 \# You can specify a static IP   \# For Dynamic IP   \# networks:   \#  \- npm\_proxy   ports:     \- '80:80' \# Public HTTP Port. Port Forwarding on Router is ON.     \- '443:443' \# Public HTTPS Port. Port Forwarding on Router is ON.     \- '81:81' \# Admin Web Port. Port Forwarding on Router is OFF. Internal Home Network Access only \- 192.168.89.254:81.   volumes:     \- $DOCKERDIR/appdata/npm/config:/config     \- $DOCKERDIR/appdata/npm/letsencrypt:/etc/letsencrypt     \- $DOCKERDIR/appdata/npm/data:/data   environment:     DB\_SQLITE\_FILE: "/config/database.sqlite"     DISABLE\_IPV6: 'true' |
| :---- | :---- |

Here are some notes about the Nginx Proxy Manager Docker Compose:

* We are using the **common-keys-core** docker extension, which should automatically set the network to **npm\_proxy** and the restart policy to **always**.  
* We are choosing to setup a static IP for the container. While I have also included network block for dynamic IP (docker will randomly assign an IP address in the **npm\_proxy** range), those lines are commented out. As mentioned before in Docker extensions, by providing a **networks** block here, we are overwriting the keys set by **common-keys-core**.  
* We are exposing ports, 80, 443, and 81 outside the container. So you should be able to access Nginx Proxy Manager web interfaces in 2 ways:  
  1. **Using Docker Host IP:** In this tutorial, it is http://192.168.1.100:81, since we are connecting containers port 81 to the host's port 81\.  
  2. **Using Container IP:** We use the static IP we set above http://192.168.89.254:81.  
* Access is available only from your home network and without secure HTTPS. This is OK for now. The whole point of installing Nginx Proxy Manager is to get around this and we will soon see how to do that.  
* The environmental variable **$DOCKERDIR** is already defined in our **.env** file.

You can customize the paths but it should be OK to leave everything as-is.

Starting and Testing Containers

After saving the docker-compose.yml file, run the following command to start the container and check if the app is accessible:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml up \-d |
| :---- | :---- |

![Starting Nginx Proxy Manager][image12]Starting Nginx Proxy Manager  
Usually, I also like to check the logs to ensure there are no errors:

| 1 | sudo docker-compose \-f \~/docker/docker-compose.yml logs \-tf \--tail="50" npm |
| :---- | :---- |

![Nginx Proxy Manager Docker Compose Logs][image13]Nginx Proxy Manager Docker Compose Logs  
If everything looks OK in the logs, press **Ctrl+C** to exit. Verify that you are able to access Nginx Proxy Manager's web interface as described above.

**Note:** Repeat the above sequence of starting the stack and checking logs after adding each container to docker-compose.yml file.  
Setting Up Reverse Proxy for Nginx Proxy Manager's Web Interface

As I mentioned at the beginning of this guide, convering app configurations is not the purpose of this guide. However, reverse proxy is so important to this setup. So I will touch on the basic steps to put the apps in this guide behind Nginx reverse proxy:

1. Change the default Nginx Proxy Manager login (Username: **admin@example.com** and Password: **changeme**).  
2. Ensure that you have DNS records setup on Cloudflare or your DNS provider, as described earlier: root domain A record pointing to WAN IP and wildcard CNAME (or a specific subdomain) pointing to the root domain.  
3. From the Domain Page on Cloudflare, click on API Tokens, create an API token with **Edit Zone DNS** template. Scope it to your specific domain name for improved security.  
4. Open Nginx Proxy Manager, go to **SSL Certificates** and add a new certificate. Fill in **domain.com** and **\*.domain.com** and your email. Use a DNS Challenge with the scoped API key you created previously. After a few minutes your LetsEncrypt certificates should be ready.  
5. On Nginx Proxy Manager, go to **Hosts** and add new Proxy host. Provide a domain name for the app (e.g. **npm.simpletechie.com**), choose **http** for scheme, **npm** for Hostname/IP (**npm** is the service name in docker-compose.yml for Nginx Proxy Manager), **81** for port (Web UI port of Nginx Proxy Manager. Enable **Block Common Exploits**.  
   Next, under **SSL** tab, pick the certificate you just created for the domain. Enable all other options (Force SSL, HTTP/2, HSTS, and HSTS Subdomains) and save. The app, in this case Nginx Proxy Manager Web UI, should now be accessible through **https://npm.domain.com**.

Here are a few example Proxy hosts created on Nginx Proxy Manager.

![Example Proxy Hosts On Nginx Proxy Manager][image14]Example Proxy Hosts On Nginx Proxy Manager

**Which reverse proxy do you use or plan to use for your Docker stack?**

*  Traefik  
*  Nginx Proxy Manager  
*  HAProxy  
*  Caddy  
*  Others  
*  I do not use a proxy

[View Results](https://www.smarthomebeginner.com/docker-media-server-2022/#ViewPollResults)

#### 2\. Portainer \- WebUI for Containers

We have covered [Portainer installation](https://www.smarthomebeginner.com/install-portainer-using-docker/) previously. [Portainer](https://github.com/portainer/portainer) provides a WebUI to manage all your docker containers. I strongly recommend this for newbies.

![Portainer Webui For Docker][image15]Portainer \- Webui To Manage Docker Containers  
It even allows several advanced admin tasks, including setting up stacks, managing containers, volumes, networks, etc.

Here is the **Portainer docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 | \# Portainer \- WebUI for Containers portainer:   \<\<: \*common-keys-core \# See EXTENSION FIELDS at the top   container\_name: portainer   image: portainer/portainer-ce:latest   command: \-H unix:///var/run/docker.sock \# Use Docker Socket Proxy and comment this line out, for improved security.   \# command: \-H tcp://socket-proxy:2375 \# Use this instead, if you have Socket Proxy enabled.   networks:     \- npm\_proxy   ports: \# Comment out if using Nginx Proxy Manager to access portainer WebUI.     \- "9000:9000"   volumes:     \- /var/run/docker.sock:/var/run/docker.sock:ro \# Use Docker Socket Proxy and comment this line out, for improved security.     \- $DOCKERDIR/appdata/portainer/data:/data \# Change to local directory if you want to save/transfer config locally.   environment:     \- TZ=$TZ |
| :---- | :---- |

Here are some notes about the Portainer Docker Compose (I am leaving out some of the explanations already covered under Nginx Proxy Manager):

* We are connecting Portainer to the docker socket. This is OK. For improved security, if you decided to use [Docker Socket Proxy](https://www.smarthomebeginner.com/traefik-docker-security-best-practices/#9_Use_a_Docker_Socket_Proxy), then I have also provided the line to use, as a comment.  
* Portainer is connected to the **npm\_proxy** network, which is required to put it behind Nginx Proxy Manager. Once configured portainer can now be accessed in 2 or 3 ways:  
  1. **Using Docker Host IP:** In this tutorial, it is **http://192.168.1.100:9000**, since we are connecting container's port 9000 to the host's port 9000\.  
  2. **Using Container IP:** But we did not set a static IP for portainer. So we do not know what IP was assigned to Portainer container. There are ways to find out but we won't cover that in this post.  
  3. **Using Domain Name:** Assuming you now have SSL certificates and Proxy host created on Nginx proxy manager and proper DNS records on your DNS provider, you can access portainer from anywhere in the world using: **https://portainer.example.com** (of course, use your domain name).  
* All portainer data is being stored in a portainer-specific folder within **appdata**.

Once again, start the container and check the logs to make sure Portainer docker container is working fine before proceeding.

Downloaders

With the frontend apps in place, let us add some downloaders. There are many downloaders available. But I am only recommending one for torrents and one for usenet. Check out my Github Repo for a few more docker-compose examples.

Add the following header to docker-compose.yml file to begin.

| 1 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# DOWNLOADERS |
| :---- | :---- |

#### 3\. Nzbget \- Binary newsgrabber (NZB downloader)

[NZBGet](https://nzbget.net/) is a binary downloader, which downloads files from Usenet based on information given in nzb-files. \[**Read:** [Complete Usenet Guide: Is Usenet better than torrents?](https://www.smarthomebeginner.com/complete-usenet-guide/)\]

It can run on almost any device \- classic PC, NAS, media player, SAT-receiver, WLAN-router, etc.

The past versions of my docker-compose files had SABnzbd. But after several years the general feeling was that it felt a bit heavy. It served me well for many years and I just needed a change. So I switched to Nzbget and it has been working great also.

![Nzbget Interface][image16]Nzbget Interface  
Here is the **Nzbget docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 | \# nzbget \- Binary newsgrabber (NZB downloader) nzbget:   \<\<: \*common-keys-apps \# See EXTENSION FIELDS at the top   image: lscr.io/linuxserver/nzbget   container\_name: nzbget   networks:     npm\_proxy:       ipv4\_address: 192.168.89.216   ports:     \- "6789:6789"   volumes:     \- $DOCKERDIR/appdata/nzbget:/config     \- $DATADIR/downloads:/data/libraries     \#\#HostDirectory:ContainerDirectory     \- /media/libraries/movies:/data/movies     \- /media/libraries/tv:/data/tv    environment:     \<\<: \*default-tz-puid-pgid |
| :---- | :---- |

Here again we are setting a static IP in the **npm\_proxy** network for Nzbget. So if you want to add Nzbget to Sonarr or Radarr as a downloader, you could use to the static IP or the hostname (**nzbget**), as long as they are all in the same network (**npm\_proxy**).

We are mount the **appdata/nzbget** folder for storing Nzbget configs and a folder for Nzbget to download stuff into.

Start the container and check the logs to make sure Nzbget docker container is working fine before proceeding. Nzbget should be available at **192.168.89.216:6789** (container IP) or **192.168.1.100:6789** (docker host IP) or **https://nzbget.domain.com** (if you setup **nzbget** Proxy host on Nginx Proxy Manager).

Personal Video Recorders (PVRs)

The next section is one of the coolest ones. Personal Video Recorder apps help with aggregating content from various sources and organizing them for you.

Let us add the section header for PVR apps:

| 1 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# PVRS |
| :---- | :---- |

There are several home server apps for media aggregation: such as Radarr, Sonarr, Lidarr, Readarr, etc. (basically at "arr"-apps). \[**Read:** [9 Best Home Server Apps to Automate Media Management](https://www.smarthomebeginner.com/best-home-server-apps/)\]

We will look at Radarr and Sonarr in detail in this guide. But Lidarr and Sonarr are very easy to add to your media server docker stack. Just copy-paste the docker-compose examples from my [GitHub repo](https://github.com/htpcBeginner/docker-traefik) and you should be good to go.

#### 4\. Radarr \- Movie management

[Radarr](https://radarr.video/) is a Movie PVR. You add the movies you want to see to Radarr and it will search various bittorrent and [Usenet providers](https://www.smarthomebeginner.com/go/newshosting) for the movie. If it is available, Radarr will grab the index file and send it to your bittorrent client or NZB client for downloading.

Once the download is complete it can rename your movie to a specified format and move it to a folder of your choice (movie library). It can even update your Plex library or notify you when a new movie is ready for you to watch. \[**Read:** [CouchPotato vs SickBeard, SickRage, or Sonarr for beginners](https://www.smarthomebeginner.com/couchpotato-vs-sickbeard-sickrage-sonarr/)\]

![Radarr - Movie Download And Organization][image17]Radarr \- Movie Download And Organization  
We have already covered [Radarr installation on Ubuntu](https://www.smarthomebeginner.com/install-radarr-on-ubuntu/), as well as, using [docker](https://www.smarthomebeginner.com/install-radarr-using-docker/). Docker-compose makes it easier to install.

Here is the **Radarr docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 | \# Radarr \- Movie management radarr:   \<\<: \*common-keys-media \# See EXTENSION FIELDS at the top   image: lscr.io/linuxserver/radarr:nightly \# latest tag was causing "Error parsing column 45"   container\_name: radarr   networks:     npm\_proxy:       ipv4\_address: 192.168.89.164   ports:     \- "7878:7878"   volumes:     \- $DOCKERDIR/appdata/radarr:/config     \- $DATADIR/downloads:/data/downloads     \- $DATADIR/media:/data/media     \- "/etc/localtime:/etc/localtime:ro"   environment:     \<\<: \*default-tz-puid-pgid |
| :---- | :---- |

Nothing fancy to configure here. Just the config folder for radarr settings, the downloads folder, and the media folder that stores all your media.

Start the container and check the logs to make sure Radarr docker container is working fine before proceeding. Radarr should be available at **192.168.89.164:7878** (container IP) or **192.168.1.100:7878** (docker host IP) or **https://radarr.domain.com** (if you setup **radarr** Proxy host on Nginx Proxy Manager).

#### 5\. Sonarr \- TV Show Management

[Sonarr](https://sonarr.tv/) is a PVR for TV Shows. You add the shows you want to see to Sonarr and it will search various bittorrent and [Usenet providers](https://www.smarthomebeginner.com/go/newshosting) for the show episodes. If it is available, Sonarr will grab the index file and send it to your bitorrent client or NZB client for downloading.

Once the download is complete it can rename your episode to a specified format and move it to a folder of your choice (TV Show library). It can even update your Plex library or notify you when a new episode is ready for you to watch.

![Sonarr - Tv Shows Download And Organization][image18]Sonarr \- Tv Shows Download And Organization  
We have previously covered Sonarr installation on [Ubuntu](https://www.smarthomebeginner.com/install-nzbdrone-on-ubuntu/), [Windows](https://www.smarthomebeginner.com/install-sonarr-on-ubuntu/) and [Docker](https://www.smarthomebeginner.com/install-sonarr-using-docker/). Docker compose makes it easier to install.

Here is the **Sonarr docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 | \# Sonarr \- TV Shows management sonarr:   \<\<: \*common-keys-media \# See EXTENSION FIELDS at the top   image: lscr.io/linuxserver/sonarr   container\_name: sonarr   networks:     npm\_proxy:       ipv4\_address: 192.168.89.167   ports:     \- "8989:8989"   volumes:     \- $DOCKERDIR/appdata/sonarr:/config     \- $DATADIR/downloads:/data/downloads     \- $DATADIR/media:/data/media     \- "/etc/localtime:/etc/localtime:ro"   environment:     \<\<: \*default-tz-puid-pgid |
| :---- | :---- |

Customize the config folder for sonarr settings, the downloads folder, and the media folder that stores all your media.

Start the container and check the logs to make sure Sonarr docker container is working fine before proceeding. Sonarr should be available at **192.168.89.167:8989** (container IP) or **192.168.1.100:8989** (docker host IP) or **https://sonarr.domain.com** (if you setup **sonarr** Proxy host on Nginx Proxy Manager).

Media Server Apps

This section is why you are probably here. There are several [music server apps](https://www.smarthomebeginner.com/best-music-server-software-options/). For videos, there is [Plex, Jellyfin, Emby, and Kodi](https://www.smarthomebeginner.com/plex-vs-emby-kodi-jellyfin-2020/).

We are going to cover only the three I recommend. Airsonic-Advanced (successor to Airsonic) for music serving. Plex and Jellyfin for media serving.

Cloudflare Cache and Media Servers

If you access your media servers through a proxy-enabled (orange-cloud) CNAME (e.g. **https://plex.domain.com**), then, turn off Cloudflare caching using page rules. It is against Cloudflare ToS to pass media through their caching system. Your account will be disabled.

There is a limit of 3 page rules on free accounts. For this reason, I prefix my media server CNAMEs with a common string (e.g. **prox**air.domain.com, **prox**plex.domain.com, and **prox**jf.domain.com). Now I can use wildard page rule (https://prox\*.domain.com/\*) and disable caching for all these subdomains.

![Cloudflare Page Rule To Bypass Cache For Media][image19]Cloudflare Page Rule To Bypass Cache For Media  
You could use whatever prefix (e.g. docker, my, etc.) you prefer as long as the prefix is not part of any other CNAMEs. This applies all media servers discussed in this guide: Plex, Jellyfin, and Airsonic.

Add the following header to your **docker-compose.yml** to begin.

| 1 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# MEDIA |
| :---- | :---- |

**Which media server(s) do you use?**

*  Plex  
*  Jellyfin  
*  Emby  
*  Kodi  
*  Media Portal  
*  Subsonic  
*  Airsonic  
*  Madsonic  
*  Stremio  
*  Medusa  
*  Other

[View Results](https://www.smarthomebeginner.com/docker-media-server-2022/#ViewPollResults)

#### 6\. Plex \- Media Server \- INSTALL THIS DIRECTLY ON THE OS

[Plex media server](https://www.plex.tv/) is a free media server that can stream local and internet content to you several of your devices. It has a server component that catalogs your media (movies, tv shows, photos, videos, music, etc.). \[**Read:** [10 Best Media Server for Plex \+ one SURPRISING bonus \[2022\]](https://www.smarthomebeginner.com/best-media-server-for-plex-2022/)\]

To stream, you need the client app installed on [compatible Plex client devices](https://www.smarthomebeginner.com/best-plex-client-devices-2022/). This can cost some money.

![Plex - Docker Media Server][image20]Plex Media Server  
With free movies, TV, curated content, and Plexamp music, lifetime Plex Pass is a great value.

Best Plex Client Devices:

1. [*NVIDIA SHIELD TV Pro Home Media Server*](https://www.amazon.com/dp/B07YP9FBMM/?tag=shbeg-20) *\- $199.99 ![Editors Pick][image21]*  
2. [*Amazon Fire TV Streaming Media Player*](https://www.amazon.com/dp/B00U3FPN4U/?tag=htpcbeg-20) *\- $89.99*  
3. [*Roku Premiere+ 4K UHD*](https://www.amazon.com/dp/B01LXUZPQU/?tag=htpcbeg-20) *\- $83.99*  
4. [*CanaKit Raspberry Pi 3 Complete Starter Kit*](https://www.amazon.com/dp/B01C6Q2GSY/?tag=htpcbeg-20) *\- $69.99*  
5. [*Xbox One 500 GB Console*](https://www.amazon.com/dp/B00KAI3KW2/?tag=htpcbeg-20) *\- $264.99*

We have covered plex in detail, including comparing [Plex, Jellyfin, Emby, and Kodi](https://www.smarthomebeginner.com/plex-vs-emby-kodi-jellyfin-2020/) and installation of Plex on various platforms: [XBox One](https://www.smarthomebeginner.com/how-to-install-plex-on-xbox-one/), [PS4](https://www.smarthomebeginner.com/how-to-install-plex-on-ps4/), [Windows Server](https://www.smarthomebeginner.com/install-plex-on-windows-server-2016/), and [Ubuntu Server](https://www.smarthomebeginner.com/install-plex-on-ubuntu/). We have even described [Plex docker setup](https://www.smarthomebeginner.com/install-plex-using-docker/).

With Docker compose you can set up Plex much more easily. Here is the **Plex docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 | \# Plex \- Media Server plexms:   \<\<: \*common-keys-media \# See EXTENSION FIELDS at the top   image: plexinc/pms-docker:public   container\_name: plexms   ports:     \- "32400:32400/tcp"     \- "3005:3005/tcp"     \- "8324:8324/tcp"     \- "32469:32469/tcp"     \- "1900:1900/udp" \# Conflicts with xTeVe and Synology default ports     \- "32410:32410/udp"     \- "32412:32412/udp"     \- "32413:32413/udp"     \- "32414:32414/udp"     \# \- "33400:33400" \# If you use Plex Web Tools   \#devices:   \#  \- /dev/dri:/dev/dri \# for harware transcoding   volumes:     \- $DOCKERDIR/appdata/plexms:/config     \- $DATADIR/media:/media     \- /dev/shm:/transcode   environment:     TZ: $TZ     HOSTNAME: "dockerPlex"     PLEX\_CLAIM\_FILE: $PLEX\_CLAIM     PLEX\_UID: $PUID     PLEX\_GID: $PGID     ADVERTISE\_IP: http://$SERVER\_IP:32400/ |
| :---- | :---- |

As with other apps, we are setting a folder for Plex configuration and the media folder. **/dev/shm** is the RAM memory, which we are passing for transcoding purposes. If you are short on memory, you could comment this out.

If your docker host has a graphics card (you will see **/dev/dri**) that you can use for hardware accelerated transcoding then you can pass this on. This is especially useful for [NASes that support Plex](https://www.smarthomebeginner.com/best-nas-with-plex-server-support-2022/) (e.g. Synology).

In addition to the environmental variables already defined, you will also have to define **PLEX\_CLAIM**, which is your [Plex claim token](https://support.plex.tv/articles/204059436-finding-an-authentication-token-x-plex-token/).

Start the container and check the logs to make sure **Plex media server docker** is working fine before proceeding. Plex should be available at **192.168.1.100:32400/web** (docker host IP) or **https://myplex.domain.com** (if you setup **myplex** Proxy host on Nginx Proxy Manager). You could also set a static IP for the container like other services described above.

**Note:** The first time you try to access a new Plex server you will either have to be on the local Plex server machine and use **http://localhost:32400/web** or use the IP address of the Plex server (e.g. **http://192.168.1.100:32400/web**). You will not be able to access the Plex server using the domain name (**https://myplex.domain.com**). You may setup a Firefox (see Docker Compose in my GitHub compose yml files) container on the same Docker network as Plex and use the internal IP of Plex server, if required.  
Media File Management

In this next section, we are going to add some complementary apps to enchance our media server experience. This is beginner level docker media server guide, I am only going to showcase one example.

But at the end of this guide, you will find docker-compose examples to a few more cool ones. And there is my [GitHub repo](https://github.com/htpcBeginner/docker-traefik) too, which as many more.

First, let's add the header.

| 1 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# MEDIA FILE MANAGEMENT |
| :---- | :---- |

#### 7\. Bazarr \- Subtitle Management

[Bazarr](https://www.bazarr.media/) is a companion application to Sonarr and Radarr that manages and downloads subtitles based on your requirements.

It supports automatic searches based on the criteria you set, manual searches, and even subtitle upgrades.

![Bazarr - Subtitle Management For Media Servers][image22]Bazarr \- Subtitle Management For Media Servers  
Here is the **Bazarr docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 | \# Bazarr \- Subtitle Management bazarr:   \<\<: \*common-keys-media \# See EXTENSION FIELDS at the top   image: lscr.io/linuxserver/bazarr   container\_name: bazarr   ports:     \- "6767:6767"   volumes:     \- $DOCKERDIR/appdata/bazarr:/config     \- $DATADIR/media:/data/media   environment:     \<\<: \*default-tz-puid-pgid |
| :---- | :---- |

Like most Linuxserver.io images, there is not much to configure here except the folders.

Start the container and check the logs to make sure Bazarr docker container is working fine before proceeding. Bazarr should be available at **192.168.1.100:6767/web** (docker host IP) or **https://bazarr.domain.com** (if you setup **bazarr** Proxy host on Nginx Proxy Manager). You could also set a static IP for the container like other services described above.

Utility Apps

The next section is utilities \- apps that enhance the functionality of stack or simplifies certain tasks. Let us begin by adding the utilities header to our docker-compose.yml.

| 1 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# UTILITIES |
| :---- | :---- |

#### 8\. Dozzle \- Real-time Docker Log Viewer

[Dozzle](https://dozzle.dev/#more) is a simple and responsive application that provides you with a web based interface to monitor your Docker container logs live. It doesn’t store log information, it is for live monitoring of your container logs only.

I quickly became a big fan of it. Dozzle allows you to monitor logs of all your docker containers in real-time. This helps to troubleshoot and fix issues.

![Following Logs With Dozzle][image23]Following Logs With Dozzle  
Here is the **Dozzle docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 | \# Dozzle \- Real-time Docker Log Viewer dozzle:   \<\<: \*common-keys-apps \# See EXTENSION FIELDS at the top   image: amir20/dozzle:latest   container\_name: dozzle   networks:     \- npm\_proxy   ports:     \- "8081:8080" \# qBittorrent is using port 8080\.   environment:     DOZZLE\_LEVEL: info     DOZZLE\_TAILSIZE: 300     DOZZLE\_FILTER: "status=running"     \# DOZZLE\_FILTER: "label=log\_me" \# limits logs displayed to containers with this label.     \# DOCKER\_HOST: tcp://socket-proxy:2375 \# Use this instead if you have Socket Proxy enabled.   volumes:     \- /var/run/docker.sock:/var/run/docker.sock \# Use Docker Socket Proxy and comment this line for improved security. |
| :---- | :---- |

As you can see from the variables, you can customize what you see a little bit.

May be I should have put this up high on this list, because you can have dozzle up and running in one window and monitor the logs of the containers as you keep building your stack.

Start the container and check the logs to make sure Dozzle docker container is working fine before proceeding. Dozzle should be available at **192.168.1.100:8081** (docker host IP) or **https://dozzle.domain.com** (if you setup **dozzle** Proxy host on Nginx Proxy Manager). You could also set a static IP for the container like other services described above.

Maintenance Apps

Finally, we are going to add few maintenance apps to docker-compose media server stack. These apps will help us keep our stack up-to-date and lean. So, let us begin by adding the following secion:

| 1 | \#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\#\# MAINTENANCE |
| :---- | :---- |

#### 9\. Docker-GC \- Automatic Docker Garbage Collection

Over time, **/var/lib/docker** folder will fill up with left over images, volumes, etc. This can easily get up to several tens of Gigabytes. Because I do so much testing, mine has gone up to 150 GB.

The [docker-gc-cron](https://github.com/clockworksoul/docker-gc-cron) container will periodically run to automatically clean up unused containers and images. It is useful if you build or pull several containers and your space is limited (like in my case virtual machine on a Cloud server).

By default, the process will run each night at midnight, but the timing and other behaviors can be precisely specified using standard cron syntax.

Here is the **Docker Garbage Collection docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 | \# Docker-GC \- Automatic Docker Garbage Collection \# Create docker-gc-exclude file dockergc:   \<\<: \*common-keys-apps \# See EXTENSION FIELDS at the top   image: clockworksoul/docker-gc-cron:latest   container\_name: docker-gc   volumes:     \- /var/run/docker.sock:/var/run/docker.sock \# Use Docker Socket Proxy and comment this line for improved security.     \- $DOCKERDIR/appdata/docker-gc/docker-gc-exclude:/etc/docker-gc-exclude \# Create empty file   environment:     CRON: 0 0 0 \* \* ? \# Everyday at midnight. Previously 0 0 \* \* \*     FORCE\_IMAGE\_REMOVAL: 1     FORCE\_CONTAINER\_REMOVAL: 0     GRACE\_PERIOD\_SECONDS: 604800     DRY\_RUN: 0     CLEAN\_UP\_VOLUMES: 1     TZ: $TZ     \# DOCKER\_HOST: tcp://socket-proxy:2375 \# Use this if you have Socket Proxy enabled. |
| :---- | :---- |

The only thing you need to remember is to create an empty **docker-gc-exclude** file, as docker cannot create files (only directories).

Start the container and check the logs to make sure Garbage Collection Docker container is working fine before proceeding.

#### 10\. WatchTower \- Automatic Docker Container Updates

So we have built a **kickass docker media server** but it would be a pain if we have to monitor each container and update it manually. This is where [Watchtower](https://github.com/containrrr/watchtower) comes in.

Watchtower monitors your Docker containers. If their images in the Docker Hub change, then watchtower will pull the new image, shutdown the running container and restart with the new image and the options you originally set for the container while deploying. You can specify the frequency of update check as time interval or as cron time.

Here is the **Watchtower docker-compose example** to copy-paste into your compose file (pay attention to blank spaces at the beginning of each line):

| 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 | \# WatchTower \- Automatic Docker Container Updates watchtower:   \<\<: \*common-keys-core \# See EXTENSION FIELDS at the top   image: containrrr/watchtower   container\_name: watchtower   volumes:     \- /var/run/docker.sock:/var/run/docker.sock \# Use Docker Socket Proxy and comment this line for improved security.   environment:     TZ: $TZ     WATCHTOWER\_CLEANUP: "true"     WATCHTOWER\_REMOVE\_VOLUMES: "true"     WATCHTOWER\_INCLUDE\_STOPPED: "true"     WATCHTOWER\_NO\_STARTUP\_MESSAGE: "false"     WATCHTOWER\_SCHEDULE: "0 30 12 \* \* \*" \# Everyday at 12:30     \# DOCKER\_HOST: tcp://socket-proxy:2375 \# Use this if you have Socket Proxy enabled.     DOCKER\_API\_VERSION: "1.40" |
| :---- | :---- |

Nothing much to configure here except the schedule. I have it going every day at 12:30 pm. It just runs in the background and does its job.

Start the container and check the logs to make sure Watchtower docker container is working fine before proceeding.

### **More Media Server Apps**

The media server apps listed above are what I consider as key to a kickass media server based on Docker. However, there are a few more apps that are nice to have.

This guide is already several thousand words long. So I have included the docker compose examples for the following apps in my [Github Repo](https://github.com/htpcBeginner/docker-traefik) (docker-compose.yml).

By now, you should be quite familiar with copy-pasting it from my GitHub repo and customizing any needed environmental variables. So it should be a breeze to add the following apps to your setup if you choose to.

14. **qBittorrent \- Torrent downloader without VPN:** In case you want an alternative to Transmission-VPN. This one is without VPN.  
15. **Lidarr \- Music Management:** Like Radarr and Sonarr but for Music. Setup is very similar to Radarr/Sonarr described above.  
16. **Readarr \- Books management:** Like Radarr and Sonarr but for Books. Setup is very similar to Radarr/Sonarr described above.  
17. **Prowlarr \- Indexer Proxy:** A proxy service for torrents and usenet. Plus it allows you to manually search for stuff. Don't think twice about adding it to your stack. I used to use Jackett and NzbHydra. Prowlarr combines the functionalities of both and better integrates with arr-apps.  
18. **Jellyfin \- Media Server:** An open-source and free alterantive to Plex that is getting more popular by the day.  
19. **Tautulli \- Plex Stats and Monitoring:** For monitoring Plex usage.  
20. **Ombi \- Media Requests:** Share your library with friends, collect content requests, and pass them on to Radarr/Sonarr.  
21. **Picard \- Music Library Tagging and Management:** Great for tagging and organizing music (like beets but with a GUI).  
22. **Handbrake \- Video Conversion (Transcoding and compression):** Great to convert/transcode video files when needed.  
23. **Heimdall \- Application Dashboard:** Once your stack grows, you may probably want a dashboard to easily access all your apps. 

# CLOSING THOUGHTS

There you have it. A ten-thousand word post on how to setup a media server from scratch using Docker and Ubuntu. If this helped I would greatly appreciate you showing your support of my work in one or more ways listed above.

To take full advantage of Cloudflare free plan, including the proxy feature (orange-cloud) that enhances security and performance, be sure to follow my [Cloudflare tweaks for Traefik.](https://www.smarthomebeginner.com/cloudflare-settings-for-traefik-docker/)

## Troubleshooting

If you follow the guide word-to-word, you should be fine. However, something may go wrong. Feel free to [join our disord community](https://www.smarthomebeginner.com/discord) to ask around or just chat with like-minded people. But before you do, here are some common mistakes and fixes for those.

Page does not load due to too many redirects.

**![This Page Is Not Working Due To Too Many Redirects][image24]**This Page Is Not Working Due To Too Many Redirects  
Almost 100% of the time, this is due to not enabling Cloudflare Full or Strict SSL.

### **Did not Find Expected Key**

**![Did Not Find Expected Key - Docker Compose][image25]**Did Not Find Expected Key \- Docker Compose  
Check the indentation in docker-compose.yml. In the above case, line 335 had one extra space in the front that threw off the indentation as shown below.

![Docker Compose Indentation Error][image26]Docker Compose Indentation Error  
Environmental Variable Not Set

If you forget to add any of the environmental variables to the **.env** file, you will see the following error.

![Docker Compose Environmental Variable Not Set][image27]Docker Compose Environmental Variable Not Set  
Notice that the container still starts. But, you won't be able to access the web app. This is why I suggest starting and testing each app, before you go on to add more.

### **NZBGet Directory: Cannot create directory/Unrar errors**

Paths that you map under both paths AND categories must align to the MAPPED locations inside the docker-compose file \- this means that it more than likely will be /data/downloads NOT /media/downloads

## [Backup Folders](https://drive.google.com/drive/u/0/folders/1dWlpcmFpskAro_3nPOVmxsUpw3hqdNuO)
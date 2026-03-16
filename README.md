*This project has been created as part of the 42 curriculum by algaboya.*

# Inception

## Description
**Inception** is a System Administration project designed to introduce virtualization through the manual dockerization of a complete service stack. The goal is to set up a small infrastructure composed of several services, each running in its own container, using **Docker Compose**. 

The infrastructure includes:
* **NGINX**: A web server configured with TLS 1.2/1.3 for secure communication.
* **WordPress + php-fpm**: A content management system running via the FastCGI Process Manager.
* **MariaDB**: A relational database to store site data.
* **Alpine Linux**: The base operating system for all containers to ensure a minimal and secure footprint.

---

## Instructions
The project is managed through a `Makefile` located at the root of the repository.

### Prerequisites
* A Linux-based system (Debian or Alpine preferred).
* **Docker** and **Docker Compose** installed.
* Ensure your domain (e.g., `algaboya.42.fr`) is mapped to `127.0.0.1` in your `/etc/hosts` file.

### Execution
1. **Build and Start the Stack**:
    ```bash
    make
    ```
    *This creates the necessary host directories, builds the custom images, and starts the containers in detached mode.*

2. **Stop the Stack**:
    ```bash
    make stop
    ```

3. **Stop and Remove Containers**:
    ```bash
    make down
    ```

4. **Clean Volumes and Networks**:
    ```bash
    make clean
    ```

5. **Full Cleanup (remove all data, images, and volumes)**:
    ```bash
    make fclean
    ```

---

## Project Description & Technical Choices
The project relies on **Docker** to ensure environment consistency. All source files and Dockerfiles are located in the `srcs/` directory.

### Design Choices
* **Container Isolation**: Each service (Nginx, MariaDB, WordPress) is strictly isolated in its own container following the microservices architecture.
* **Security**: Only port 443 is exposed. Communication between WordPress and MariaDB occurs via an internal Docker network.
* **Persistence**: WordPress and MariaDB data are stored using bind mounts on the host to ensure persistence and easy access.

### Technical Comparisons

| Feature | Virtual Machines (VMs) | Docker Containers |
| :--- | :--- | :--- |
| **Architecture** | Full OS per VM with a Hypervisor. | Shared Host Kernel with isolated User Space. |
| **Resource Usage** | High (GBs of RAM/Disk). | Low (MBs of RAM/Disk). |
| **Startup Time** | Minutes. | Seconds. |

* **Secrets vs Environment Variables**: Environment variables are simple to configure but visible through `docker inspect`. Secrets are more secure, stored in memory, and only accessible to the specific container.
* **Docker Network vs Host Network**: Docker bridge networks provide container isolation. Host networking removes isolation and exposes host IPs directly.
* **Docker Volumes vs Bind Mounts**: Volumes are Docker-managed and portable. Bind mounts link specific host directories to the container, providing direct access but depending on host paths and permissions.

---

## Resources & AI Usage
### Resources
* [Docker Documentation](https://docs.docker.com/)
* [Docker Compose Documentation](https://docs.docker.com/compose/)
* [Alpine Linux Packages](https://pkgs.alpinelinux.org/)
* [NGINX SSL/TLS Guide](https://nginx.org/en/docs/http/configuring_https_servers.html)
* [WordPress Docker Guide](https://hub.docker.com/_/wordpress)

### AI Usage
AI tools (Gemini) were used for:
* **Debugging**: Fixing PHP-FPM and Nginx connection issues.
* **Automation**: Generating the initial `wp-config.php` auto-configuration logic.
* **Documentation**: Writing comparisons between Docker and VMs, and explaining technical choices.
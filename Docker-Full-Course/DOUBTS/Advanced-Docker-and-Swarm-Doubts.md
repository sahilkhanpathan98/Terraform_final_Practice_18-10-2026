# Advanced Docker and Swarm Doubts

## 1. Namespaces kya alag karte hain?

Namespaces container ko system resources ka isolated view dete hain. Example: PID namespace mein do containers apne-apne process view mein PID 1 dekh sakte hain, jabki host par unke host PIDs alag hote hain.

Namespaces ka matlab separate kernel nahi. Containers host Linux kernel share karte hain.

## 2. cgroups aur Namespaces mein difference?

- Namespaces: process/network/hostname/mount jaise resources ka view isolate.
- cgroups: CPU, memory, I/O jaise resource usage account/limit.
- Easy memory: Namespaces = alag view; cgroups = resource control.

## 3. Container isolation ka matlab communication block hai?

Nahi. Isolation ka matlab controlled separation hai. Same user-defined Docker network par Frontend backend ko service/container name se reach kar sakta hai. Network membership aur firewall rules communication control karte hain.

## 4. Docker Swarm kya hai?

Docker Swarm Docker Engine ka built-in clustering/orchestration mode hai. Multiple Docker hosts ko cluster banakar services aur replicas manage karta hai.

## 5. Swarm mein Manager aur Worker ka kaam?

- Manager: cluster state maintain, service scheduling/management.
- Worker: manager ke assigned tasks run karta hai.
- Manager node bhi tasks run kar sakta hai, unless scheduling availability/constraints configured differently.

## 6. Teen EC2 par containers kaise aate hain?

1. Har EC2 par Docker Engine install karo.
2. First EC2 par `docker swarm init` chalao.
3. Manager output mein jo exact worker join command aaye, use baaki EC2 par run karo.
4. Manager par `docker service create --name web --replicas 3 nginx` chalao.
5. `docker service ps web` se node placement dekho.

Important: `--replicas 3` ka matlab 3 tasks total, automatically exactly one per server nahi. Scheduler placement/capacity ke hisaab se choose karta hai. One-per-node chahiye toh placement constraints/preferences aur cluster capacity samajhkar configure karein.

## 7. Kya Swarm Manager hi container run karta hai?

Manager cluster control/scheduling karta hai. Task manager node par bhi run ho sakta hai, ya worker node par. Manager-only node behavior configure kiya ja sakta hai. Actual container process us node ke Docker Engine par run hota hai jahan task schedule hua.

## 8. Kya Swarm Docker daemon karta hai?

Docker daemon/Engine har node par container runtime operations karta hai. Swarm mode cluster-level desired state aur scheduling manage karta hai. Dono connected hain, lekin same role nahi.

## 9. Docker vs Kubernetes

Docker Engine image build/run ke liye; Swarm Docker ka orchestration mode; Kubernetes independent orchestration platform. Kubernetes containerd/CRI-O jaise runtimes use karta hai; Docker Engine ko direct runtime ke roop mein use karna ab standard nahi.

## 10. `docker service scale backend=5` ka matlab?

Swarm service ke desired replicas 5 set hote hain. Scheduler cluster nodes par tasks place karta hai aur desired count maintain karne ki koshish karta hai.

## 11. Container running hai, lekin website nahi khul rahi – kya check karein?

1. `docker ps -a` – container status.
2. `docker logs NAME` – app error.
3. `docker port NAME` – port mapping.
4. `docker exec -it NAME sh` – container ke andar app/process/port test.
5. `docker network inspect NETWORK` – network connectivity.
6. EC2 Security Group, host firewall, app bind address aur healthcheck.

## 12. Docker logs empty kyun?

`docker logs` generally container process ke STDOUT/STDERR ko show karta hai. Agar app sirf internal file mein log kar rahi hai, toh Docker logs mein automatically nahi dikhega. App ko stdout/stderr par log karna configure karein ya file log collection set karein.

// user/fcfstest.c 
#include "kernel/types.h" 
#include "kernel/stat.h" 
#include "user/user.h" 
 
void 
cpu_work(int id) 
{ 
  volatile int i, j; 
  for(i = 0; i < 40000; i++) { 
    for(j = 0; j < 20000; j++) { 
      // Burn CPU cycles 
    } 
  } 
} 
 
int 
main(int argc, char *argv[]) 
{ 
  printf("Starting FCFS Scheduler Test...\n"); 
 
  for(int i = 1; i <= 3; i++) { 
    int pid = fork(); 
    if(pid == 0) { 
      printf("[Child %d | PID %d] Started executing\n", i, getpid()); 
      cpu_work(i); 
      printf("[Child %d | PID %d] Finished executing\n", i, getpid()); 
      exit(0); 
    } 
    pause(2); // Wait 2 ticks so each child gets a distinct ctime 
  } 
 
  for(int i = 0; i < 3; i++) { 
    wait(0); 
  } 
 
  printf("All children completed.\n"); 
  exit(0); 
}
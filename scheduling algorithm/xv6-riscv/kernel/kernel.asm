
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	1c813103          	ld	sp,456(sp) # 8000a1c8 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	03e000ef          	jal	80000054 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80000022:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80000026:	577d                	li	a4,-1
    80000028:	177e                	slli	a4,a4,0x3f
    8000002a:	8fd9                	or	a5,a5,a4

static inline void
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000002c:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80000030:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000034:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    80000038:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r"(x));
    8000003c:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80000040:	000f4737          	lui	a4,0xf4
    80000044:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000048:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000004a:	14d79073          	csrw	stimecmp,a5
}
    8000004e:	6422                	ld	s0,8(sp)
    80000050:	0141                	addi	sp,sp,16
    80000052:	8082                	ret

0000000080000054 <start>:
{
    80000054:	1141                	addi	sp,sp,-16
    80000056:	e406                	sd	ra,8(sp)
    80000058:	e022                	sd	s0,0(sp)
    8000005a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    8000005c:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000060:	7779                	lui	a4,0xffffe
    80000062:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb2e7>
    80000066:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000068:	6705                	lui	a4,0x1
    8000006a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000006e:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000070:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000074:	00001797          	auipc	a5,0x1
    80000078:	dba78793          	addi	a5,a5,-582 # 80000e2e <main>
    8000007c:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    80000080:	4781                	li	a5,0
    80000082:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    80000086:	67c1                	lui	a5,0x10
    80000088:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000008a:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    8000008e:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    80000092:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    80000096:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    8000009a:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    8000009e:	57fd                	li	a5,-1
    800000a0:	83a9                	srli	a5,a5,0xa
    800000a2:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    800000a6:	47bd                	li	a5,15
    800000a8:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    800000ac:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    800000b0:	4705                	li	a4,1
    800000b2:	1776                	slli	a4,a4,0x3d
    800000b4:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    800000b6:	30a79073          	csrw	0x30a,a5
  timerinit();
    800000ba:	f63ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    800000be:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c2:	2781                	sext.w	a5,a5
}

static inline void
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r"(x));
    800000c4:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c6:	30200073          	mret
}
    800000ca:	60a2                	ld	ra,8(sp)
    800000cc:	6402                	ld	s0,0(sp)
    800000ce:	0141                	addi	sp,sp,16
    800000d0:	8082                	ret

00000000800000d2 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d2:	7119                	addi	sp,sp,-128
    800000d4:	fc86                	sd	ra,120(sp)
    800000d6:	f8a2                	sd	s0,112(sp)
    800000d8:	f4a6                	sd	s1,104(sp)
    800000da:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    800000dc:	06c05a63          	blez	a2,80000150 <consolewrite+0x7e>
    800000e0:	f0ca                	sd	s2,96(sp)
    800000e2:	ecce                	sd	s3,88(sp)
    800000e4:	e8d2                	sd	s4,80(sp)
    800000e6:	e4d6                	sd	s5,72(sp)
    800000e8:	e0da                	sd	s6,64(sp)
    800000ea:	fc5e                	sd	s7,56(sp)
    800000ec:	f862                	sd	s8,48(sp)
    800000ee:	f466                	sd	s9,40(sp)
    800000f0:	8aaa                	mv	s5,a0
    800000f2:	8b2e                	mv	s6,a1
    800000f4:	8a32                	mv	s4,a2
  int i = 0;
    800000f6:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    800000f8:	02000c13          	li	s8,32
    800000fc:	02000c93          	li	s9,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000100:	5bfd                	li	s7,-1
    80000102:	a035                	j	8000012e <consolewrite+0x5c>
    if (nn > n - i)
    80000104:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000108:	86ce                	mv	a3,s3
    8000010a:	01648633          	add	a2,s1,s6
    8000010e:	85d6                	mv	a1,s5
    80000110:	f8040513          	addi	a0,s0,-128
    80000114:	1cc020ef          	jal	800022e0 <either_copyin>
    80000118:	03750e63          	beq	a0,s7,80000154 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011c:	85ce                	mv	a1,s3
    8000011e:	f8040513          	addi	a0,s0,-128
    80000122:	786000ef          	jal	800008a8 <uartwrite>
    i += nn;
    80000126:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    8000012a:	0144da63          	bge	s1,s4,8000013e <consolewrite+0x6c>
    if (nn > n - i)
    8000012e:	409a093b          	subw	s2,s4,s1
    80000132:	0009079b          	sext.w	a5,s2
    80000136:	fcfc57e3          	bge	s8,a5,80000104 <consolewrite+0x32>
    8000013a:	8966                	mv	s2,s9
    8000013c:	b7e1                	j	80000104 <consolewrite+0x32>
    8000013e:	7906                	ld	s2,96(sp)
    80000140:	69e6                	ld	s3,88(sp)
    80000142:	6a46                	ld	s4,80(sp)
    80000144:	6aa6                	ld	s5,72(sp)
    80000146:	6b06                	ld	s6,64(sp)
    80000148:	7be2                	ld	s7,56(sp)
    8000014a:	7c42                	ld	s8,48(sp)
    8000014c:	7ca2                	ld	s9,40(sp)
    8000014e:	a819                	j	80000164 <consolewrite+0x92>
  int i = 0;
    80000150:	4481                	li	s1,0
    80000152:	a809                	j	80000164 <consolewrite+0x92>
    80000154:	7906                	ld	s2,96(sp)
    80000156:	69e6                	ld	s3,88(sp)
    80000158:	6a46                	ld	s4,80(sp)
    8000015a:	6aa6                	ld	s5,72(sp)
    8000015c:	6b06                	ld	s6,64(sp)
    8000015e:	7be2                	ld	s7,56(sp)
    80000160:	7c42                	ld	s8,48(sp)
    80000162:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000164:	8526                	mv	a0,s1
    80000166:	70e6                	ld	ra,120(sp)
    80000168:	7446                	ld	s0,112(sp)
    8000016a:	74a6                	ld	s1,104(sp)
    8000016c:	6109                	addi	sp,sp,128
    8000016e:	8082                	ret

0000000080000170 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000170:	711d                	addi	sp,sp,-96
    80000172:	ec86                	sd	ra,88(sp)
    80000174:	e8a2                	sd	s0,80(sp)
    80000176:	e4a6                	sd	s1,72(sp)
    80000178:	e0ca                	sd	s2,64(sp)
    8000017a:	fc4e                	sd	s3,56(sp)
    8000017c:	f852                	sd	s4,48(sp)
    8000017e:	f456                	sd	s5,40(sp)
    80000180:	f05a                	sd	s6,32(sp)
    80000182:	1080                	addi	s0,sp,96
    80000184:	8aaa                	mv	s5,a0
    80000186:	8a2e                	mv	s4,a1
    80000188:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    8000018a:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018e:	00012517          	auipc	a0,0x12
    80000192:	08250513          	addi	a0,a0,130 # 80012210 <cons>
    80000196:	23b000ef          	jal	80000bd0 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    8000019a:	00012497          	auipc	s1,0x12
    8000019e:	07648493          	addi	s1,s1,118 # 80012210 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a2:	00012917          	auipc	s2,0x12
    800001a6:	10690913          	addi	s2,s2,262 # 800122a8 <cons+0x98>
  while (n > 0) {
    800001aa:	0d305463          	blez	s3,80000272 <consoleread+0x102>
    while (cons.r == cons.w) {
    800001ae:	0984a783          	lw	a5,152(s1)
    800001b2:	09c4a703          	lw	a4,156(s1)
    800001b6:	0af71963          	bne	a4,a5,80000268 <consoleread+0xf8>
      if (killed(myproc())) {
    800001ba:	728010ef          	jal	800018e2 <myproc>
    800001be:	79d010ef          	jal	8000215a <killed>
    800001c2:	e925                	bnez	a0,80000232 <consoleread+0xc2>
      sleep_prepare(&cons.r);
    800001c4:	854a                	mv	a0,s2
    800001c6:	53b010ef          	jal	80001f00 <sleep_prepare>
      release(&cons.lock);
    800001ca:	8526                	mv	a0,s1
    800001cc:	291000ef          	jal	80000c5c <release>
      sleep();
    800001d0:	56d010ef          	jal	80001f3c <sleep>
      acquire(&cons.lock);
    800001d4:	8526                	mv	a0,s1
    800001d6:	1fb000ef          	jal	80000bd0 <acquire>
    while (cons.r == cons.w) {
    800001da:	0984a783          	lw	a5,152(s1)
    800001de:	09c4a703          	lw	a4,156(s1)
    800001e2:	fcf70ce3          	beq	a4,a5,800001ba <consoleread+0x4a>
    800001e6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001e8:	00012717          	auipc	a4,0x12
    800001ec:	02870713          	addi	a4,a4,40 # 80012210 <cons>
    800001f0:	0017869b          	addiw	a3,a5,1
    800001f4:	08d72c23          	sw	a3,152(a4)
    800001f8:	07f7f693          	andi	a3,a5,127
    800001fc:	9736                	add	a4,a4,a3
    800001fe:	01874703          	lbu	a4,24(a4)
    80000202:	00070b9b          	sext.w	s7,a4

    if (c == C('D')) { // end-of-file
    80000206:	4691                	li	a3,4
    80000208:	04db8663          	beq	s7,a3,80000254 <consoleread+0xe4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000020c:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000210:	4685                	li	a3,1
    80000212:	faf40613          	addi	a2,s0,-81
    80000216:	85d2                	mv	a1,s4
    80000218:	8556                	mv	a0,s5
    8000021a:	07a020ef          	jal	80002294 <either_copyout>
    8000021e:	57fd                	li	a5,-1
    80000220:	04f50863          	beq	a0,a5,80000270 <consoleread+0x100>
      break;

    dst++;
    80000224:	0a05                	addi	s4,s4,1
    --n;
    80000226:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    80000228:	47a9                	li	a5,10
    8000022a:	04fb8d63          	beq	s7,a5,80000284 <consoleread+0x114>
    8000022e:	6be2                	ld	s7,24(sp)
    80000230:	bfad                	j	800001aa <consoleread+0x3a>
        release(&cons.lock);
    80000232:	00012517          	auipc	a0,0x12
    80000236:	fde50513          	addi	a0,a0,-34 # 80012210 <cons>
    8000023a:	223000ef          	jal	80000c5c <release>
        return -1;
    8000023e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000240:	60e6                	ld	ra,88(sp)
    80000242:	6446                	ld	s0,80(sp)
    80000244:	64a6                	ld	s1,72(sp)
    80000246:	6906                	ld	s2,64(sp)
    80000248:	79e2                	ld	s3,56(sp)
    8000024a:	7a42                	ld	s4,48(sp)
    8000024c:	7aa2                	ld	s5,40(sp)
    8000024e:	7b02                	ld	s6,32(sp)
    80000250:	6125                	addi	sp,sp,96
    80000252:	8082                	ret
      if (n < target) {
    80000254:	0009871b          	sext.w	a4,s3
    80000258:	01677a63          	bgeu	a4,s6,8000026c <consoleread+0xfc>
        cons.r--;
    8000025c:	00012717          	auipc	a4,0x12
    80000260:	04f72623          	sw	a5,76(a4) # 800122a8 <cons+0x98>
    80000264:	6be2                	ld	s7,24(sp)
    80000266:	a031                	j	80000272 <consoleread+0x102>
    80000268:	ec5e                	sd	s7,24(sp)
    8000026a:	bfbd                	j	800001e8 <consoleread+0x78>
    8000026c:	6be2                	ld	s7,24(sp)
    8000026e:	a011                	j	80000272 <consoleread+0x102>
    80000270:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000272:	00012517          	auipc	a0,0x12
    80000276:	f9e50513          	addi	a0,a0,-98 # 80012210 <cons>
    8000027a:	1e3000ef          	jal	80000c5c <release>
  return target - n;
    8000027e:	413b053b          	subw	a0,s6,s3
    80000282:	bf7d                	j	80000240 <consoleread+0xd0>
    80000284:	6be2                	ld	s7,24(sp)
    80000286:	b7f5                	j	80000272 <consoleread+0x102>

0000000080000288 <consputc>:
{
    80000288:	1141                	addi	sp,sp,-16
    8000028a:	e406                	sd	ra,8(sp)
    8000028c:	e022                	sd	s0,0(sp)
    8000028e:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    80000290:	10000793          	li	a5,256
    80000294:	00f50863          	beq	a0,a5,800002a4 <consputc+0x1c>
    uartputc_sync(c);
    80000298:	6b6000ef          	jal	8000094e <uartputc_sync>
}
    8000029c:	60a2                	ld	ra,8(sp)
    8000029e:	6402                	ld	s0,0(sp)
    800002a0:	0141                	addi	sp,sp,16
    800002a2:	8082                	ret
    uartputc_sync('\b');
    800002a4:	4521                	li	a0,8
    800002a6:	6a8000ef          	jal	8000094e <uartputc_sync>
    uartputc_sync(' ');
    800002aa:	02000513          	li	a0,32
    800002ae:	6a0000ef          	jal	8000094e <uartputc_sync>
    uartputc_sync('\b');
    800002b2:	4521                	li	a0,8
    800002b4:	69a000ef          	jal	8000094e <uartputc_sync>
    800002b8:	b7d5                	j	8000029c <consputc+0x14>

00000000800002ba <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002ba:	1101                	addi	sp,sp,-32
    800002bc:	ec06                	sd	ra,24(sp)
    800002be:	e822                	sd	s0,16(sp)
    800002c0:	e426                	sd	s1,8(sp)
    800002c2:	1000                	addi	s0,sp,32
    800002c4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c6:	00012517          	auipc	a0,0x12
    800002ca:	f4a50513          	addi	a0,a0,-182 # 80012210 <cons>
    800002ce:	103000ef          	jal	80000bd0 <acquire>

  switch (c) {
    800002d2:	47d5                	li	a5,21
    800002d4:	08f48f63          	beq	s1,a5,80000372 <consoleintr+0xb8>
    800002d8:	0297c563          	blt	a5,s1,80000302 <consoleintr+0x48>
    800002dc:	47a1                	li	a5,8
    800002de:	0ef48463          	beq	s1,a5,800003c6 <consoleintr+0x10c>
    800002e2:	47c1                	li	a5,16
    800002e4:	10f49563          	bne	s1,a5,800003ee <consoleintr+0x134>
  case C('P'): // Print process list.
    procdump();
    800002e8:	044020ef          	jal	8000232c <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ec:	00012517          	auipc	a0,0x12
    800002f0:	f2450513          	addi	a0,a0,-220 # 80012210 <cons>
    800002f4:	169000ef          	jal	80000c5c <release>
}
    800002f8:	60e2                	ld	ra,24(sp)
    800002fa:	6442                	ld	s0,16(sp)
    800002fc:	64a2                	ld	s1,8(sp)
    800002fe:	6105                	addi	sp,sp,32
    80000300:	8082                	ret
  switch (c) {
    80000302:	07f00793          	li	a5,127
    80000306:	0cf48063          	beq	s1,a5,800003c6 <consoleintr+0x10c>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000030a:	00012717          	auipc	a4,0x12
    8000030e:	f0670713          	addi	a4,a4,-250 # 80012210 <cons>
    80000312:	0a072783          	lw	a5,160(a4)
    80000316:	09872703          	lw	a4,152(a4)
    8000031a:	9f99                	subw	a5,a5,a4
    8000031c:	07f00713          	li	a4,127
    80000320:	fcf766e3          	bltu	a4,a5,800002ec <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000324:	47b5                	li	a5,13
    80000326:	0cf48763          	beq	s1,a5,800003f4 <consoleintr+0x13a>
      consputc(c);
    8000032a:	8526                	mv	a0,s1
    8000032c:	f5dff0ef          	jal	80000288 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000330:	00012797          	auipc	a5,0x12
    80000334:	ee078793          	addi	a5,a5,-288 # 80012210 <cons>
    80000338:	0a07a683          	lw	a3,160(a5)
    8000033c:	0016871b          	addiw	a4,a3,1
    80000340:	0007061b          	sext.w	a2,a4
    80000344:	0ae7a023          	sw	a4,160(a5)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	97b6                	add	a5,a5,a3
    8000034e:	00978c23          	sb	s1,24(a5)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	47a9                	li	a5,10
    80000354:	0cf48563          	beq	s1,a5,8000041e <consoleintr+0x164>
    80000358:	4791                	li	a5,4
    8000035a:	0cf48263          	beq	s1,a5,8000041e <consoleintr+0x164>
    8000035e:	00012797          	auipc	a5,0x12
    80000362:	f4a7a783          	lw	a5,-182(a5) # 800122a8 <cons+0x98>
    80000366:	9f1d                	subw	a4,a4,a5
    80000368:	08000793          	li	a5,128
    8000036c:	f8f710e3          	bne	a4,a5,800002ec <consoleintr+0x32>
    80000370:	a07d                	j	8000041e <consoleintr+0x164>
    80000372:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000374:	00012717          	auipc	a4,0x12
    80000378:	e9c70713          	addi	a4,a4,-356 # 80012210 <cons>
    8000037c:	0a072783          	lw	a5,160(a4)
    80000380:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000384:	00012497          	auipc	s1,0x12
    80000388:	e8c48493          	addi	s1,s1,-372 # 80012210 <cons>
    while (cons.e != cons.w &&
    8000038c:	4929                	li	s2,10
    8000038e:	02f70863          	beq	a4,a5,800003be <consoleintr+0x104>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000392:	37fd                	addiw	a5,a5,-1
    80000394:	07f7f713          	andi	a4,a5,127
    80000398:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    8000039a:	01874703          	lbu	a4,24(a4)
    8000039e:	03270263          	beq	a4,s2,800003c2 <consoleintr+0x108>
      cons.e--;
    800003a2:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003a6:	10000513          	li	a0,256
    800003aa:	edfff0ef          	jal	80000288 <consputc>
    while (cons.e != cons.w &&
    800003ae:	0a04a783          	lw	a5,160(s1)
    800003b2:	09c4a703          	lw	a4,156(s1)
    800003b6:	fcf71ee3          	bne	a4,a5,80000392 <consoleintr+0xd8>
    800003ba:	6902                	ld	s2,0(sp)
    800003bc:	bf05                	j	800002ec <consoleintr+0x32>
    800003be:	6902                	ld	s2,0(sp)
    800003c0:	b735                	j	800002ec <consoleintr+0x32>
    800003c2:	6902                	ld	s2,0(sp)
    800003c4:	b725                	j	800002ec <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003c6:	00012717          	auipc	a4,0x12
    800003ca:	e4a70713          	addi	a4,a4,-438 # 80012210 <cons>
    800003ce:	0a072783          	lw	a5,160(a4)
    800003d2:	09c72703          	lw	a4,156(a4)
    800003d6:	f0f70be3          	beq	a4,a5,800002ec <consoleintr+0x32>
      cons.e--;
    800003da:	37fd                	addiw	a5,a5,-1
    800003dc:	00012717          	auipc	a4,0x12
    800003e0:	ecf72a23          	sw	a5,-300(a4) # 800122b0 <cons+0xa0>
      consputc(BACKSPACE);
    800003e4:	10000513          	li	a0,256
    800003e8:	ea1ff0ef          	jal	80000288 <consputc>
    800003ec:	b701                	j	800002ec <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    800003ee:	ee048fe3          	beqz	s1,800002ec <consoleintr+0x32>
    800003f2:	bf21                	j	8000030a <consoleintr+0x50>
      consputc(c);
    800003f4:	4529                	li	a0,10
    800003f6:	e93ff0ef          	jal	80000288 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003fa:	00012797          	auipc	a5,0x12
    800003fe:	e1678793          	addi	a5,a5,-490 # 80012210 <cons>
    80000402:	0a07a703          	lw	a4,160(a5)
    80000406:	0017069b          	addiw	a3,a4,1
    8000040a:	0006861b          	sext.w	a2,a3
    8000040e:	0ad7a023          	sw	a3,160(a5)
    80000412:	07f77713          	andi	a4,a4,127
    80000416:	97ba                	add	a5,a5,a4
    80000418:	4729                	li	a4,10
    8000041a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000041e:	00012797          	auipc	a5,0x12
    80000422:	e8c7a723          	sw	a2,-370(a5) # 800122ac <cons+0x9c>
        wakeup(&cons.r);
    80000426:	00012517          	auipc	a0,0x12
    8000042a:	e8250513          	addi	a0,a0,-382 # 800122a8 <cons+0x98>
    8000042e:	33f010ef          	jal	80001f6c <wakeup>
    80000432:	bd6d                	j	800002ec <consoleintr+0x32>

0000000080000434 <consoleinit>:

void
consoleinit(void)
{
    80000434:	1141                	addi	sp,sp,-16
    80000436:	e406                	sd	ra,8(sp)
    80000438:	e022                	sd	s0,0(sp)
    8000043a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000043c:	00007597          	auipc	a1,0x7
    80000440:	bc458593          	addi	a1,a1,-1084 # 80007000 <etext>
    80000444:	00012517          	auipc	a0,0x12
    80000448:	dcc50513          	addi	a0,a0,-564 # 80012210 <cons>
    8000044c:	70e000ef          	jal	80000b5a <initlock>

  uartinit();
    80000450:	400000ef          	jal	80000850 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000454:	00022797          	auipc	a5,0x22
    80000458:	f2c78793          	addi	a5,a5,-212 # 80022380 <devsw>
    8000045c:	00000717          	auipc	a4,0x0
    80000460:	d1470713          	addi	a4,a4,-748 # 80000170 <consoleread>
    80000464:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000466:	00000717          	auipc	a4,0x0
    8000046a:	c6c70713          	addi	a4,a4,-916 # 800000d2 <consolewrite>
    8000046e:	ef98                	sd	a4,24(a5)
}
    80000470:	60a2                	ld	ra,8(sp)
    80000472:	6402                	ld	s0,0(sp)
    80000474:	0141                	addi	sp,sp,16
    80000476:	8082                	ret

0000000080000478 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000478:	7139                	addi	sp,sp,-64
    8000047a:	fc06                	sd	ra,56(sp)
    8000047c:	f822                	sd	s0,48(sp)
    8000047e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    80000480:	c219                	beqz	a2,80000486 <printint+0xe>
    80000482:	08054063          	bltz	a0,80000502 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000486:	4881                	li	a7,0
    80000488:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000048c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000048e:	00007617          	auipc	a2,0x7
    80000492:	2a260613          	addi	a2,a2,674 # 80007730 <digits>
    80000496:	883e                	mv	a6,a5
    80000498:	2785                	addiw	a5,a5,1
    8000049a:	02b57733          	remu	a4,a0,a1
    8000049e:	9732                	add	a4,a4,a2
    800004a0:	00074703          	lbu	a4,0(a4)
    800004a4:	00e68023          	sb	a4,0(a3)
  } while ((x /= base) != 0);
    800004a8:	872a                	mv	a4,a0
    800004aa:	02b55533          	divu	a0,a0,a1
    800004ae:	0685                	addi	a3,a3,1
    800004b0:	feb773e3          	bgeu	a4,a1,80000496 <printint+0x1e>

  if (sign)
    800004b4:	00088a63          	beqz	a7,800004c8 <printint+0x50>
    buf[i++] = '-';
    800004b8:	1781                	addi	a5,a5,-32
    800004ba:	97a2                	add	a5,a5,s0
    800004bc:	02d00713          	li	a4,45
    800004c0:	fee78423          	sb	a4,-24(a5)
    800004c4:	0028079b          	addiw	a5,a6,2

  while (--i >= 0)
    800004c8:	02f05963          	blez	a5,800004fa <printint+0x82>
    800004cc:	f426                	sd	s1,40(sp)
    800004ce:	f04a                	sd	s2,32(sp)
    800004d0:	fc840713          	addi	a4,s0,-56
    800004d4:	00f704b3          	add	s1,a4,a5
    800004d8:	fff70913          	addi	s2,a4,-1
    800004dc:	993e                	add	s2,s2,a5
    800004de:	37fd                	addiw	a5,a5,-1
    800004e0:	1782                	slli	a5,a5,0x20
    800004e2:	9381                	srli	a5,a5,0x20
    800004e4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004e8:	fff4c503          	lbu	a0,-1(s1)
    800004ec:	d9dff0ef          	jal	80000288 <consputc>
  while (--i >= 0)
    800004f0:	14fd                	addi	s1,s1,-1
    800004f2:	ff249be3          	bne	s1,s2,800004e8 <printint+0x70>
    800004f6:	74a2                	ld	s1,40(sp)
    800004f8:	7902                	ld	s2,32(sp)
}
    800004fa:	70e2                	ld	ra,56(sp)
    800004fc:	7442                	ld	s0,48(sp)
    800004fe:	6121                	addi	sp,sp,64
    80000500:	8082                	ret
    x = -xx;
    80000502:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    80000506:	4885                	li	a7,1
    x = -xx;
    80000508:	b741                	j	80000488 <printint+0x10>

000000008000050a <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000050a:	7131                	addi	sp,sp,-192
    8000050c:	fc86                	sd	ra,120(sp)
    8000050e:	f8a2                	sd	s0,112(sp)
    80000510:	e8d2                	sd	s4,80(sp)
    80000512:	0100                	addi	s0,sp,128
    80000514:	8a2a                	mv	s4,a0
    80000516:	e40c                	sd	a1,8(s0)
    80000518:	e810                	sd	a2,16(s0)
    8000051a:	ec14                	sd	a3,24(s0)
    8000051c:	f018                	sd	a4,32(s0)
    8000051e:	f41c                	sd	a5,40(s0)
    80000520:	03043823          	sd	a6,48(s0)
    80000524:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    80000528:	0000a797          	auipc	a5,0xa
    8000052c:	cbc7a783          	lw	a5,-836(a5) # 8000a1e4 <panicking>
    80000530:	c3a1                	beqz	a5,80000570 <printk+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000532:	00840793          	addi	a5,s0,8
    80000536:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000053a:	000a4503          	lbu	a0,0(s4)
    8000053e:	28050763          	beqz	a0,800007cc <printk+0x2c2>
    80000542:	f4a6                	sd	s1,104(sp)
    80000544:	f0ca                	sd	s2,96(sp)
    80000546:	ecce                	sd	s3,88(sp)
    80000548:	e4d6                	sd	s5,72(sp)
    8000054a:	e0da                	sd	s6,64(sp)
    8000054c:	f862                	sd	s8,48(sp)
    8000054e:	f466                	sd	s9,40(sp)
    80000550:	f06a                	sd	s10,32(sp)
    80000552:	ec6e                	sd	s11,24(sp)
    80000554:	4981                	li	s3,0
    if (cx != '%') {
    80000556:	02500a93          	li	s5,37
    c1 = c2 = 0;
    if (c0)
      c1 = fmt[i + 1] & 0xff;
    if (c1)
      c2 = fmt[i + 2] & 0xff;
    if (c0 == 'd') {
    8000055a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if (c0 == 'l' && c1 == 'd') {
    8000055e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    80000562:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    80000566:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    8000056a:	07000d93          	li	s11,112
    8000056e:	a01d                	j	80000594 <printk+0x8a>
    acquire(&pr.lock);
    80000570:	00012517          	auipc	a0,0x12
    80000574:	d4850513          	addi	a0,a0,-696 # 800122b8 <pr>
    80000578:	658000ef          	jal	80000bd0 <acquire>
    8000057c:	bf5d                	j	80000532 <printk+0x28>
      consputc(cx);
    8000057e:	d0bff0ef          	jal	80000288 <consputc>
      continue;
    80000582:	84ce                	mv	s1,s3
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000584:	0014899b          	addiw	s3,s1,1
    80000588:	013a07b3          	add	a5,s4,s3
    8000058c:	0007c503          	lbu	a0,0(a5)
    80000590:	20050b63          	beqz	a0,800007a6 <printk+0x29c>
    if (cx != '%') {
    80000594:	ff5515e3          	bne	a0,s5,8000057e <printk+0x74>
    i++;
    80000598:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i + 0] & 0xff;
    8000059c:	009a07b3          	add	a5,s4,s1
    800005a0:	0007c903          	lbu	s2,0(a5)
    if (c0)
    800005a4:	20090b63          	beqz	s2,800007ba <printk+0x2b0>
      c1 = fmt[i + 1] & 0xff;
    800005a8:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    800005ac:	86be                	mv	a3,a5
    if (c1)
    800005ae:	c789                	beqz	a5,800005b8 <printk+0xae>
      c2 = fmt[i + 2] & 0xff;
    800005b0:	009a0733          	add	a4,s4,s1
    800005b4:	00274683          	lbu	a3,2(a4)
    if (c0 == 'd') {
    800005b8:	03690963          	beq	s2,s6,800005ea <printk+0xe0>
    } else if (c0 == 'l' && c1 == 'd') {
    800005bc:	05890363          	beq	s2,s8,80000602 <printk+0xf8>
    } else if (c0 == 'u') {
    800005c0:	0d990663          	beq	s2,s9,8000068c <printk+0x182>
    } else if (c0 == 'x') {
    800005c4:	11a90d63          	beq	s2,s10,800006de <printk+0x1d4>
    } else if (c0 == 'p') {
    800005c8:	15b90663          	beq	s2,s11,80000714 <printk+0x20a>
      printptr(va_arg(ap, uint64));
    } else if (c0 == 'c') {
    800005cc:	06300793          	li	a5,99
    800005d0:	18f90563          	beq	s2,a5,8000075a <printk+0x250>
      consputc(va_arg(ap, uint));
    } else if (c0 == 's') {
    800005d4:	07300793          	li	a5,115
    800005d8:	18f90b63          	beq	s2,a5,8000076e <printk+0x264>
      if ((s = va_arg(ap, char *)) == 0)
        s = "(null)";
      for (; *s; s++)
        consputc(*s);
    } else if (c0 == '%') {
    800005dc:	03591b63          	bne	s2,s5,80000612 <printk+0x108>
      consputc('%');
    800005e0:	02500513          	li	a0,37
    800005e4:	ca5ff0ef          	jal	80000288 <consputc>
    800005e8:	bf71                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005ea:	f8843783          	ld	a5,-120(s0)
    800005ee:	00878713          	addi	a4,a5,8
    800005f2:	f8e43423          	sd	a4,-120(s0)
    800005f6:	4605                	li	a2,1
    800005f8:	45a9                	li	a1,10
    800005fa:	4388                	lw	a0,0(a5)
    800005fc:	e7dff0ef          	jal	80000478 <printint>
    80000600:	b751                	j	80000584 <printk+0x7a>
    } else if (c0 == 'l' && c1 == 'd') {
    80000602:	01678f63          	beq	a5,s6,80000620 <printk+0x116>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    80000606:	03878b63          	beq	a5,s8,8000063c <printk+0x132>
    } else if (c0 == 'l' && c1 == 'u') {
    8000060a:	09978e63          	beq	a5,s9,800006a6 <printk+0x19c>
    } else if (c0 == 'l' && c1 == 'x') {
    8000060e:	0fa78563          	beq	a5,s10,800006f8 <printk+0x1ee>
    } else if (c0 == 0) {
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000612:	8556                	mv	a0,s5
    80000614:	c75ff0ef          	jal	80000288 <consputc>
      consputc(c0);
    80000618:	854a                	mv	a0,s2
    8000061a:	c6fff0ef          	jal	80000288 <consputc>
    8000061e:	b79d                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000620:	f8843783          	ld	a5,-120(s0)
    80000624:	00878713          	addi	a4,a5,8
    80000628:	f8e43423          	sd	a4,-120(s0)
    8000062c:	4605                	li	a2,1
    8000062e:	45a9                	li	a1,10
    80000630:	6388                	ld	a0,0(a5)
    80000632:	e47ff0ef          	jal	80000478 <printint>
      i += 1;
    80000636:	0029849b          	addiw	s1,s3,2
    8000063a:	b7a9                	j	80000584 <printk+0x7a>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    8000063c:	06400793          	li	a5,100
    80000640:	02f68863          	beq	a3,a5,80000670 <printk+0x166>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    80000644:	07500793          	li	a5,117
    80000648:	06f68d63          	beq	a3,a5,800006c2 <printk+0x1b8>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    8000064c:	07800793          	li	a5,120
    80000650:	fcf691e3          	bne	a3,a5,80000612 <printk+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000654:	f8843783          	ld	a5,-120(s0)
    80000658:	00878713          	addi	a4,a5,8
    8000065c:	f8e43423          	sd	a4,-120(s0)
    80000660:	4601                	li	a2,0
    80000662:	45c1                	li	a1,16
    80000664:	6388                	ld	a0,0(a5)
    80000666:	e13ff0ef          	jal	80000478 <printint>
      i += 2;
    8000066a:	0039849b          	addiw	s1,s3,3
    8000066e:	bf19                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000670:	f8843783          	ld	a5,-120(s0)
    80000674:	00878713          	addi	a4,a5,8
    80000678:	f8e43423          	sd	a4,-120(s0)
    8000067c:	4605                	li	a2,1
    8000067e:	45a9                	li	a1,10
    80000680:	6388                	ld	a0,0(a5)
    80000682:	df7ff0ef          	jal	80000478 <printint>
      i += 2;
    80000686:	0039849b          	addiw	s1,s3,3
    8000068a:	bded                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000068c:	f8843783          	ld	a5,-120(s0)
    80000690:	00878713          	addi	a4,a5,8
    80000694:	f8e43423          	sd	a4,-120(s0)
    80000698:	4601                	li	a2,0
    8000069a:	45a9                	li	a1,10
    8000069c:	0007e503          	lwu	a0,0(a5)
    800006a0:	dd9ff0ef          	jal	80000478 <printint>
    800006a4:	b5c5                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006a6:	f8843783          	ld	a5,-120(s0)
    800006aa:	00878713          	addi	a4,a5,8
    800006ae:	f8e43423          	sd	a4,-120(s0)
    800006b2:	4601                	li	a2,0
    800006b4:	45a9                	li	a1,10
    800006b6:	6388                	ld	a0,0(a5)
    800006b8:	dc1ff0ef          	jal	80000478 <printint>
      i += 1;
    800006bc:	0029849b          	addiw	s1,s3,2
    800006c0:	b5d1                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006c2:	f8843783          	ld	a5,-120(s0)
    800006c6:	00878713          	addi	a4,a5,8
    800006ca:	f8e43423          	sd	a4,-120(s0)
    800006ce:	4601                	li	a2,0
    800006d0:	45a9                	li	a1,10
    800006d2:	6388                	ld	a0,0(a5)
    800006d4:	da5ff0ef          	jal	80000478 <printint>
      i += 2;
    800006d8:	0039849b          	addiw	s1,s3,3
    800006dc:	b565                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006de:	f8843783          	ld	a5,-120(s0)
    800006e2:	00878713          	addi	a4,a5,8
    800006e6:	f8e43423          	sd	a4,-120(s0)
    800006ea:	4601                	li	a2,0
    800006ec:	45c1                	li	a1,16
    800006ee:	0007e503          	lwu	a0,0(a5)
    800006f2:	d87ff0ef          	jal	80000478 <printint>
    800006f6:	b579                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006f8:	f8843783          	ld	a5,-120(s0)
    800006fc:	00878713          	addi	a4,a5,8
    80000700:	f8e43423          	sd	a4,-120(s0)
    80000704:	4601                	li	a2,0
    80000706:	45c1                	li	a1,16
    80000708:	6388                	ld	a0,0(a5)
    8000070a:	d6fff0ef          	jal	80000478 <printint>
      i += 1;
    8000070e:	0029849b          	addiw	s1,s3,2
    80000712:	bd8d                	j	80000584 <printk+0x7a>
    80000714:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000716:	f8843783          	ld	a5,-120(s0)
    8000071a:	00878713          	addi	a4,a5,8
    8000071e:	f8e43423          	sd	a4,-120(s0)
    80000722:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000726:	03000513          	li	a0,48
    8000072a:	b5fff0ef          	jal	80000288 <consputc>
  consputc('x');
    8000072e:	07800513          	li	a0,120
    80000732:	b57ff0ef          	jal	80000288 <consputc>
    80000736:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000738:	00007b97          	auipc	s7,0x7
    8000073c:	ff8b8b93          	addi	s7,s7,-8 # 80007730 <digits>
    80000740:	03c9d793          	srli	a5,s3,0x3c
    80000744:	97de                	add	a5,a5,s7
    80000746:	0007c503          	lbu	a0,0(a5)
    8000074a:	b3fff0ef          	jal	80000288 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000074e:	0992                	slli	s3,s3,0x4
    80000750:	397d                	addiw	s2,s2,-1
    80000752:	fe0917e3          	bnez	s2,80000740 <printk+0x236>
    80000756:	7be2                	ld	s7,56(sp)
    80000758:	b535                	j	80000584 <printk+0x7a>
      consputc(va_arg(ap, uint));
    8000075a:	f8843783          	ld	a5,-120(s0)
    8000075e:	00878713          	addi	a4,a5,8
    80000762:	f8e43423          	sd	a4,-120(s0)
    80000766:	4388                	lw	a0,0(a5)
    80000768:	b21ff0ef          	jal	80000288 <consputc>
    8000076c:	bd21                	j	80000584 <printk+0x7a>
      if ((s = va_arg(ap, char *)) == 0)
    8000076e:	f8843783          	ld	a5,-120(s0)
    80000772:	00878713          	addi	a4,a5,8
    80000776:	f8e43423          	sd	a4,-120(s0)
    8000077a:	0007b903          	ld	s2,0(a5)
    8000077e:	00090d63          	beqz	s2,80000798 <printk+0x28e>
      for (; *s; s++)
    80000782:	00094503          	lbu	a0,0(s2)
    80000786:	de050fe3          	beqz	a0,80000584 <printk+0x7a>
        consputc(*s);
    8000078a:	affff0ef          	jal	80000288 <consputc>
      for (; *s; s++)
    8000078e:	0905                	addi	s2,s2,1
    80000790:	00094503          	lbu	a0,0(s2)
    80000794:	f97d                	bnez	a0,8000078a <printk+0x280>
    80000796:	b3fd                	j	80000584 <printk+0x7a>
        s = "(null)";
    80000798:	00007917          	auipc	s2,0x7
    8000079c:	87090913          	addi	s2,s2,-1936 # 80007008 <etext+0x8>
      for (; *s; s++)
    800007a0:	02800513          	li	a0,40
    800007a4:	b7dd                	j	8000078a <printk+0x280>
    800007a6:	74a6                	ld	s1,104(sp)
    800007a8:	7906                	ld	s2,96(sp)
    800007aa:	69e6                	ld	s3,88(sp)
    800007ac:	6aa6                	ld	s5,72(sp)
    800007ae:	6b06                	ld	s6,64(sp)
    800007b0:	7c42                	ld	s8,48(sp)
    800007b2:	7ca2                	ld	s9,40(sp)
    800007b4:	7d02                	ld	s10,32(sp)
    800007b6:	6de2                	ld	s11,24(sp)
    800007b8:	a811                	j	800007cc <printk+0x2c2>
    800007ba:	74a6                	ld	s1,104(sp)
    800007bc:	7906                	ld	s2,96(sp)
    800007be:	69e6                	ld	s3,88(sp)
    800007c0:	6aa6                	ld	s5,72(sp)
    800007c2:	6b06                	ld	s6,64(sp)
    800007c4:	7c42                	ld	s8,48(sp)
    800007c6:	7ca2                	ld	s9,40(sp)
    800007c8:	7d02                	ld	s10,32(sp)
    800007ca:	6de2                	ld	s11,24(sp)
    }
  }
  va_end(ap);

  if (panicking == 0)
    800007cc:	0000a797          	auipc	a5,0xa
    800007d0:	a187a783          	lw	a5,-1512(a5) # 8000a1e4 <panicking>
    800007d4:	c799                	beqz	a5,800007e2 <printk+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007d6:	4501                	li	a0,0
    800007d8:	70e6                	ld	ra,120(sp)
    800007da:	7446                	ld	s0,112(sp)
    800007dc:	6a46                	ld	s4,80(sp)
    800007de:	6129                	addi	sp,sp,192
    800007e0:	8082                	ret
    release(&pr.lock);
    800007e2:	00012517          	auipc	a0,0x12
    800007e6:	ad650513          	addi	a0,a0,-1322 # 800122b8 <pr>
    800007ea:	472000ef          	jal	80000c5c <release>
  return 0;
    800007ee:	b7e5                	j	800007d6 <printk+0x2cc>

00000000800007f0 <panic>:

void
panic(char *s)
{
    800007f0:	1101                	addi	sp,sp,-32
    800007f2:	ec06                	sd	ra,24(sp)
    800007f4:	e822                	sd	s0,16(sp)
    800007f6:	e426                	sd	s1,8(sp)
    800007f8:	e04a                	sd	s2,0(sp)
    800007fa:	1000                	addi	s0,sp,32
    800007fc:	84aa                	mv	s1,a0
  panicking = 1;
    800007fe:	4905                	li	s2,1
    80000800:	0000a797          	auipc	a5,0xa
    80000804:	9f27a223          	sw	s2,-1564(a5) # 8000a1e4 <panicking>
  printk("panic: ");
    80000808:	00007517          	auipc	a0,0x7
    8000080c:	81050513          	addi	a0,a0,-2032 # 80007018 <etext+0x18>
    80000810:	cfbff0ef          	jal	8000050a <printk>
  printk("%s\n", s);
    80000814:	85a6                	mv	a1,s1
    80000816:	00007517          	auipc	a0,0x7
    8000081a:	80a50513          	addi	a0,a0,-2038 # 80007020 <etext+0x20>
    8000081e:	cedff0ef          	jal	8000050a <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000822:	0000a797          	auipc	a5,0xa
    80000826:	9b27af23          	sw	s2,-1602(a5) # 8000a1e0 <panicked>
  for (;;)
    8000082a:	a001                	j	8000082a <panic+0x3a>

000000008000082c <printkinit>:
    ;
}

void
printkinit(void)
{
    8000082c:	1141                	addi	sp,sp,-16
    8000082e:	e406                	sd	ra,8(sp)
    80000830:	e022                	sd	s0,0(sp)
    80000832:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000834:	00006597          	auipc	a1,0x6
    80000838:	7f458593          	addi	a1,a1,2036 # 80007028 <etext+0x28>
    8000083c:	00012517          	auipc	a0,0x12
    80000840:	a7c50513          	addi	a0,a0,-1412 # 800122b8 <pr>
    80000844:	316000ef          	jal	80000b5a <initlock>
}
    80000848:	60a2                	ld	ra,8(sp)
    8000084a:	6402                	ld	s0,0(sp)
    8000084c:	0141                	addi	sp,sp,16
    8000084e:	8082                	ret

0000000080000850 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    80000850:	1141                	addi	sp,sp,-16
    80000852:	e406                	sd	ra,8(sp)
    80000854:	e022                	sd	s0,0(sp)
    80000856:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000858:	100007b7          	lui	a5,0x10000
    8000085c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000860:	10000737          	lui	a4,0x10000
    80000864:	f8000693          	li	a3,-128
    80000868:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000086c:	468d                	li	a3,3
    8000086e:	10000637          	lui	a2,0x10000
    80000872:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000876:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000087a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000087e:	10000737          	lui	a4,0x10000
    80000882:	461d                	li	a2,7
    80000884:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000888:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000088c:	00006597          	auipc	a1,0x6
    80000890:	7a458593          	addi	a1,a1,1956 # 80007030 <etext+0x30>
    80000894:	00012517          	auipc	a0,0x12
    80000898:	a3c50513          	addi	a0,a0,-1476 # 800122d0 <tx_lock>
    8000089c:	2be000ef          	jal	80000b5a <initlock>
}
    800008a0:	60a2                	ld	ra,8(sp)
    800008a2:	6402                	ld	s0,0(sp)
    800008a4:	0141                	addi	sp,sp,16
    800008a6:	8082                	ret

00000000800008a8 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008a8:	715d                	addi	sp,sp,-80
    800008aa:	e486                	sd	ra,72(sp)
    800008ac:	e0a2                	sd	s0,64(sp)
    800008ae:	fc26                	sd	s1,56(sp)
    800008b0:	ec56                	sd	s5,24(sp)
    800008b2:	0880                	addi	s0,sp,80
    800008b4:	8aaa                	mv	s5,a0
    800008b6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008b8:	00012517          	auipc	a0,0x12
    800008bc:	a1850513          	addi	a0,a0,-1512 # 800122d0 <tx_lock>
    800008c0:	310000ef          	jal	80000bd0 <acquire>

  int i = 0;
  while (i < n) {
    800008c4:	06905963          	blez	s1,80000936 <uartwrite+0x8e>
    800008c8:	f84a                	sd	s2,48(sp)
    800008ca:	f44e                	sd	s3,40(sp)
    800008cc:	f052                	sd	s4,32(sp)
    800008ce:	e85a                	sd	s6,16(sp)
    800008d0:	e45e                	sd	s7,8(sp)
    800008d2:	8a56                	mv	s4,s5
    800008d4:	9aa6                	add	s5,s5,s1
    while (tx_busy != 0) {
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	91690913          	addi	s2,s2,-1770 # 8000a1ec <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    800008de:	0000a997          	auipc	s3,0xa
    800008e2:	90a98993          	addi	s3,s3,-1782 # 8000a1e8 <tx_chan>
      release(&tx_lock);
    800008e6:	00012497          	auipc	s1,0x12
    800008ea:	9ea48493          	addi	s1,s1,-1558 # 800122d0 <tx_lock>
      sleep();
      acquire(&tx_lock);
    }
    WriteReg(THR, buf[i]);
    800008ee:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008f2:	4b05                	li	s6,1
    800008f4:	a805                	j	80000924 <uartwrite+0x7c>
      sleep_prepare(&tx_chan);
    800008f6:	854e                	mv	a0,s3
    800008f8:	608010ef          	jal	80001f00 <sleep_prepare>
      release(&tx_lock);
    800008fc:	8526                	mv	a0,s1
    800008fe:	35e000ef          	jal	80000c5c <release>
      sleep();
    80000902:	63a010ef          	jal	80001f3c <sleep>
      acquire(&tx_lock);
    80000906:	8526                	mv	a0,s1
    80000908:	2c8000ef          	jal	80000bd0 <acquire>
    while (tx_busy != 0) {
    8000090c:	00092783          	lw	a5,0(s2)
    80000910:	f3fd                	bnez	a5,800008f6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000912:	000a4783          	lbu	a5,0(s4)
    80000916:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000091a:	01692023          	sw	s6,0(s2)
  while (i < n) {
    8000091e:	0a05                	addi	s4,s4,1
    80000920:	015a0663          	beq	s4,s5,8000092c <uartwrite+0x84>
    while (tx_busy != 0) {
    80000924:	00092783          	lw	a5,0(s2)
    80000928:	f7f9                	bnez	a5,800008f6 <uartwrite+0x4e>
    8000092a:	b7e5                	j	80000912 <uartwrite+0x6a>
    8000092c:	7942                	ld	s2,48(sp)
    8000092e:	79a2                	ld	s3,40(sp)
    80000930:	7a02                	ld	s4,32(sp)
    80000932:	6b42                	ld	s6,16(sp)
    80000934:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000936:	00012517          	auipc	a0,0x12
    8000093a:	99a50513          	addi	a0,a0,-1638 # 800122d0 <tx_lock>
    8000093e:	31e000ef          	jal	80000c5c <release>
}
    80000942:	60a6                	ld	ra,72(sp)
    80000944:	6406                	ld	s0,64(sp)
    80000946:	74e2                	ld	s1,56(sp)
    80000948:	6ae2                	ld	s5,24(sp)
    8000094a:	6161                	addi	sp,sp,80
    8000094c:	8082                	ret

000000008000094e <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000094e:	1101                	addi	sp,sp,-32
    80000950:	ec06                	sd	ra,24(sp)
    80000952:	e822                	sd	s0,16(sp)
    80000954:	e426                	sd	s1,8(sp)
    80000956:	1000                	addi	s0,sp,32
    80000958:	84aa                	mv	s1,a0
  if (panicking == 0)
    8000095a:	0000a797          	auipc	a5,0xa
    8000095e:	88a7a783          	lw	a5,-1910(a5) # 8000a1e4 <panicking>
    80000962:	cf95                	beqz	a5,8000099e <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    80000964:	0000a797          	auipc	a5,0xa
    80000968:	87c7a783          	lw	a5,-1924(a5) # 8000a1e0 <panicked>
    8000096c:	ef85                	bnez	a5,800009a4 <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000096e:	10000737          	lui	a4,0x10000
    80000972:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000974:	00074783          	lbu	a5,0(a4)
    80000978:	0207f793          	andi	a5,a5,32
    8000097c:	dfe5                	beqz	a5,80000974 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000097e:	0ff4f513          	zext.b	a0,s1
    80000982:	100007b7          	lui	a5,0x10000
    80000986:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    8000098a:	0000a797          	auipc	a5,0xa
    8000098e:	85a7a783          	lw	a5,-1958(a5) # 8000a1e4 <panicking>
    80000992:	cb91                	beqz	a5,800009a6 <uartputc_sync+0x58>
    pop_off();
}
    80000994:	60e2                	ld	ra,24(sp)
    80000996:	6442                	ld	s0,16(sp)
    80000998:	64a2                	ld	s1,8(sp)
    8000099a:	6105                	addi	sp,sp,32
    8000099c:	8082                	ret
    push_off();
    8000099e:	1fc000ef          	jal	80000b9a <push_off>
    800009a2:	b7c9                	j	80000964 <uartputc_sync+0x16>
    for (;;)
    800009a4:	a001                	j	800009a4 <uartputc_sync+0x56>
    pop_off();
    800009a6:	26a000ef          	jal	80000c10 <pop_off>
}
    800009aa:	b7ed                	j	80000994 <uartputc_sync+0x46>

00000000800009ac <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009ac:	1101                	addi	sp,sp,-32
    800009ae:	ec06                	sd	ra,24(sp)
    800009b0:	e822                	sd	s0,16(sp)
    800009b2:	e426                	sd	s1,8(sp)
    800009b4:	e04a                	sd	s2,0(sp)
    800009b6:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009b8:	100007b7          	lui	a5,0x10000
    800009bc:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009be:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c2:	00012517          	auipc	a0,0x12
    800009c6:	90e50513          	addi	a0,a0,-1778 # 800122d0 <tx_lock>
    800009ca:	206000ef          	jal	80000bd0 <acquire>
  if (ReadReg(LSR) & LSR_TX_IDLE) {
    800009ce:	100007b7          	lui	a5,0x10000
    800009d2:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d4:	0007c783          	lbu	a5,0(a5)
    800009d8:	0207f793          	andi	a5,a5,32
    800009dc:	e78d                	bnez	a5,80000a06 <uartintr+0x5a>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009de:	00012517          	auipc	a0,0x12
    800009e2:	8f250513          	addi	a0,a0,-1806 # 800122d0 <tx_lock>
    800009e6:	276000ef          	jal	80000c5c <release>
  if (ReadReg(LSR) & LSR_RX_READY) {
    800009ea:	100004b7          	lui	s1,0x10000
    800009ee:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    800009f0:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    800009f4:	0004c783          	lbu	a5,0(s1)
    800009f8:	8b85                	andi	a5,a5,1
    800009fa:	c38d                	beqz	a5,80000a1c <uartintr+0x70>
    return ReadReg(RHR);
    800009fc:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a00:	8bbff0ef          	jal	800002ba <consoleintr>
  while (1) {
    80000a04:	bfc5                	j	800009f4 <uartintr+0x48>
    tx_busy = 0;
    80000a06:	00009797          	auipc	a5,0x9
    80000a0a:	7e07a323          	sw	zero,2022(a5) # 8000a1ec <tx_busy>
    wakeup(&tx_chan);
    80000a0e:	00009517          	auipc	a0,0x9
    80000a12:	7da50513          	addi	a0,a0,2010 # 8000a1e8 <tx_chan>
    80000a16:	556010ef          	jal	80001f6c <wakeup>
    80000a1a:	b7d1                	j	800009de <uartintr+0x32>
  }
}
    80000a1c:	60e2                	ld	ra,24(sp)
    80000a1e:	6442                	ld	s0,16(sp)
    80000a20:	64a2                	ld	s1,8(sp)
    80000a22:	6902                	ld	s2,0(sp)
    80000a24:	6105                	addi	sp,sp,32
    80000a26:	8082                	ret

0000000080000a28 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a28:	1101                	addi	sp,sp,-32
    80000a2a:	ec06                	sd	ra,24(sp)
    80000a2c:	e822                	sd	s0,16(sp)
    80000a2e:	e426                	sd	s1,8(sp)
    80000a30:	e04a                	sd	s2,0(sp)
    80000a32:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a34:	03451793          	slli	a5,a0,0x34
    80000a38:	e7a9                	bnez	a5,80000a82 <kfree+0x5a>
    80000a3a:	84aa                	mv	s1,a0
    80000a3c:	00023797          	auipc	a5,0x23
    80000a40:	adc78793          	addi	a5,a5,-1316 # 80023518 <end>
    80000a44:	02f56f63          	bltu	a0,a5,80000a82 <kfree+0x5a>
    80000a48:	47c5                	li	a5,17
    80000a4a:	07ee                	slli	a5,a5,0x1b
    80000a4c:	02f57b63          	bgeu	a0,a5,80000a82 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a50:	6605                	lui	a2,0x1
    80000a52:	4585                	li	a1,1
    80000a54:	240000ef          	jal	80000c94 <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000a58:	00012917          	auipc	s2,0x12
    80000a5c:	89090913          	addi	s2,s2,-1904 # 800122e8 <kmem>
    80000a60:	854a                	mv	a0,s2
    80000a62:	16e000ef          	jal	80000bd0 <acquire>
  r->next = kmem.freelist;
    80000a66:	01893783          	ld	a5,24(s2)
    80000a6a:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a6c:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a70:	854a                	mv	a0,s2
    80000a72:	1ea000ef          	jal	80000c5c <release>
}
    80000a76:	60e2                	ld	ra,24(sp)
    80000a78:	6442                	ld	s0,16(sp)
    80000a7a:	64a2                	ld	s1,8(sp)
    80000a7c:	6902                	ld	s2,0(sp)
    80000a7e:	6105                	addi	sp,sp,32
    80000a80:	8082                	ret
    panic("kfree");
    80000a82:	00006517          	auipc	a0,0x6
    80000a86:	5b650513          	addi	a0,a0,1462 # 80007038 <etext+0x38>
    80000a8a:	d67ff0ef          	jal	800007f0 <panic>

0000000080000a8e <freerange>:
{
    80000a8e:	7179                	addi	sp,sp,-48
    80000a90:	f406                	sd	ra,40(sp)
    80000a92:	f022                	sd	s0,32(sp)
    80000a94:	ec26                	sd	s1,24(sp)
    80000a96:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000a98:	6785                	lui	a5,0x1
    80000a9a:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a9e:	00e504b3          	add	s1,a0,a4
    80000aa2:	777d                	lui	a4,0xfffff
    80000aa4:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aa6:	94be                	add	s1,s1,a5
    80000aa8:	0295e263          	bltu	a1,s1,80000acc <freerange+0x3e>
    80000aac:	e84a                	sd	s2,16(sp)
    80000aae:	e44e                	sd	s3,8(sp)
    80000ab0:	e052                	sd	s4,0(sp)
    80000ab2:	892e                	mv	s2,a1
    kfree(p);
    80000ab4:	7a7d                	lui	s4,0xfffff
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ab6:	6985                	lui	s3,0x1
    kfree(p);
    80000ab8:	01448533          	add	a0,s1,s4
    80000abc:	f6dff0ef          	jal	80000a28 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ac0:	94ce                	add	s1,s1,s3
    80000ac2:	fe997be3          	bgeu	s2,s1,80000ab8 <freerange+0x2a>
    80000ac6:	6942                	ld	s2,16(sp)
    80000ac8:	69a2                	ld	s3,8(sp)
    80000aca:	6a02                	ld	s4,0(sp)
}
    80000acc:	70a2                	ld	ra,40(sp)
    80000ace:	7402                	ld	s0,32(sp)
    80000ad0:	64e2                	ld	s1,24(sp)
    80000ad2:	6145                	addi	sp,sp,48
    80000ad4:	8082                	ret

0000000080000ad6 <kinit>:
{
    80000ad6:	1141                	addi	sp,sp,-16
    80000ad8:	e406                	sd	ra,8(sp)
    80000ada:	e022                	sd	s0,0(sp)
    80000adc:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ade:	00006597          	auipc	a1,0x6
    80000ae2:	56258593          	addi	a1,a1,1378 # 80007040 <etext+0x40>
    80000ae6:	00012517          	auipc	a0,0x12
    80000aea:	80250513          	addi	a0,a0,-2046 # 800122e8 <kmem>
    80000aee:	06c000ef          	jal	80000b5a <initlock>
  freerange(end, (void *)PHYSTOP);
    80000af2:	45c5                	li	a1,17
    80000af4:	05ee                	slli	a1,a1,0x1b
    80000af6:	00023517          	auipc	a0,0x23
    80000afa:	a2250513          	addi	a0,a0,-1502 # 80023518 <end>
    80000afe:	f91ff0ef          	jal	80000a8e <freerange>
}
    80000b02:	60a2                	ld	ra,8(sp)
    80000b04:	6402                	ld	s0,0(sp)
    80000b06:	0141                	addi	sp,sp,16
    80000b08:	8082                	ret

0000000080000b0a <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b0a:	1101                	addi	sp,sp,-32
    80000b0c:	ec06                	sd	ra,24(sp)
    80000b0e:	e822                	sd	s0,16(sp)
    80000b10:	e426                	sd	s1,8(sp)
    80000b12:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b14:	00011497          	auipc	s1,0x11
    80000b18:	7d448493          	addi	s1,s1,2004 # 800122e8 <kmem>
    80000b1c:	8526                	mv	a0,s1
    80000b1e:	0b2000ef          	jal	80000bd0 <acquire>
  r = kmem.freelist;
    80000b22:	6c84                	ld	s1,24(s1)
  if (r)
    80000b24:	c485                	beqz	s1,80000b4c <kalloc+0x42>
    kmem.freelist = r->next;
    80000b26:	609c                	ld	a5,0(s1)
    80000b28:	00011517          	auipc	a0,0x11
    80000b2c:	7c050513          	addi	a0,a0,1984 # 800122e8 <kmem>
    80000b30:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b32:	12a000ef          	jal	80000c5c <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000b36:	6605                	lui	a2,0x1
    80000b38:	4595                	li	a1,5
    80000b3a:	8526                	mv	a0,s1
    80000b3c:	158000ef          	jal	80000c94 <memset>
  return (void *)r;
}
    80000b40:	8526                	mv	a0,s1
    80000b42:	60e2                	ld	ra,24(sp)
    80000b44:	6442                	ld	s0,16(sp)
    80000b46:	64a2                	ld	s1,8(sp)
    80000b48:	6105                	addi	sp,sp,32
    80000b4a:	8082                	ret
  release(&kmem.lock);
    80000b4c:	00011517          	auipc	a0,0x11
    80000b50:	79c50513          	addi	a0,a0,1948 # 800122e8 <kmem>
    80000b54:	108000ef          	jal	80000c5c <release>
  if (r)
    80000b58:	b7e5                	j	80000b40 <kalloc+0x36>

0000000080000b5a <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b5a:	1141                	addi	sp,sp,-16
    80000b5c:	e422                	sd	s0,8(sp)
    80000b5e:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b60:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b62:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b66:	00053823          	sd	zero,16(a0)
}
    80000b6a:	6422                	ld	s0,8(sp)
    80000b6c:	0141                	addi	sp,sp,16
    80000b6e:	8082                	ret

0000000080000b70 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b70:	411c                	lw	a5,0(a0)
    80000b72:	e399                	bnez	a5,80000b78 <holding+0x8>
    80000b74:	4501                	li	a0,0
  return r;
}
    80000b76:	8082                	ret
{
    80000b78:	1101                	addi	sp,sp,-32
    80000b7a:	ec06                	sd	ra,24(sp)
    80000b7c:	e822                	sd	s0,16(sp)
    80000b7e:	e426                	sd	s1,8(sp)
    80000b80:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b82:	6904                	ld	s1,16(a0)
    80000b84:	543000ef          	jal	800018c6 <mycpu>
    80000b88:	40a48533          	sub	a0,s1,a0
    80000b8c:	00153513          	seqz	a0,a0
}
    80000b90:	60e2                	ld	ra,24(sp)
    80000b92:	6442                	ld	s0,16(sp)
    80000b94:	64a2                	ld	s1,8(sp)
    80000b96:	6105                	addi	sp,sp,32
    80000b98:	8082                	ret

0000000080000b9a <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b9a:	1101                	addi	sp,sp,-32
    80000b9c:	ec06                	sd	ra,24(sp)
    80000b9e:	e822                	sd	s0,16(sp)
    80000ba0:	e426                	sd	s1,8(sp)
    80000ba2:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000ba4:	100174f3          	csrrci	s1,sstatus,2
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000ba8:	51f000ef          	jal	800018c6 <mycpu>
    80000bac:	5d3c                	lw	a5,120(a0)
    80000bae:	cb99                	beqz	a5,80000bc4 <push_off+0x2a>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000bb0:	517000ef          	jal	800018c6 <mycpu>
    80000bb4:	5d3c                	lw	a5,120(a0)
    80000bb6:	2785                	addiw	a5,a5,1
    80000bb8:	dd3c                	sw	a5,120(a0)
}
    80000bba:	60e2                	ld	ra,24(sp)
    80000bbc:	6442                	ld	s0,16(sp)
    80000bbe:	64a2                	ld	s1,8(sp)
    80000bc0:	6105                	addi	sp,sp,32
    80000bc2:	8082                	ret
    mycpu()->intena = old;
    80000bc4:	503000ef          	jal	800018c6 <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000bc8:	8085                	srli	s1,s1,0x1
    80000bca:	8885                	andi	s1,s1,1
    mycpu()->intena = old;
    80000bcc:	dd64                	sw	s1,124(a0)
    80000bce:	b7cd                	j	80000bb0 <push_off+0x16>

0000000080000bd0 <acquire>:
{
    80000bd0:	1101                	addi	sp,sp,-32
    80000bd2:	ec06                	sd	ra,24(sp)
    80000bd4:	e822                	sd	s0,16(sp)
    80000bd6:	e426                	sd	s1,8(sp)
    80000bd8:	1000                	addi	s0,sp,32
    80000bda:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bdc:	fbfff0ef          	jal	80000b9a <push_off>
  if (holding(lk))
    80000be0:	8526                	mv	a0,s1
    80000be2:	f8fff0ef          	jal	80000b70 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000be6:	4705                	li	a4,1
  if (holding(lk))
    80000be8:	ed11                	bnez	a0,80000c04 <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000bea:	87ba                	mv	a5,a4
    80000bec:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bf0:	2781                	sext.w	a5,a5
    80000bf2:	ffe5                	bnez	a5,80000bea <acquire+0x1a>
  lk->cpu = mycpu();
    80000bf4:	4d3000ef          	jal	800018c6 <mycpu>
    80000bf8:	e888                	sd	a0,16(s1)
}
    80000bfa:	60e2                	ld	ra,24(sp)
    80000bfc:	6442                	ld	s0,16(sp)
    80000bfe:	64a2                	ld	s1,8(sp)
    80000c00:	6105                	addi	sp,sp,32
    80000c02:	8082                	ret
    panic("acquire");
    80000c04:	00006517          	auipc	a0,0x6
    80000c08:	44450513          	addi	a0,a0,1092 # 80007048 <etext+0x48>
    80000c0c:	be5ff0ef          	jal	800007f0 <panic>

0000000080000c10 <pop_off>:

void
pop_off(void)
{
    80000c10:	1141                	addi	sp,sp,-16
    80000c12:	e406                	sd	ra,8(sp)
    80000c14:	e022                	sd	s0,0(sp)
    80000c16:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c18:	4af000ef          	jal	800018c6 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000c1c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c20:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000c22:	e38d                	bnez	a5,80000c44 <pop_off+0x34>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000c24:	5d3c                	lw	a5,120(a0)
    80000c26:	02f05563          	blez	a5,80000c50 <pop_off+0x40>
    panic("pop_off");
  c->noff -= 1;
    80000c2a:	37fd                	addiw	a5,a5,-1
    80000c2c:	0007871b          	sext.w	a4,a5
    80000c30:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000c32:	e709                	bnez	a4,80000c3c <pop_off+0x2c>
    80000c34:	5d7c                	lw	a5,124(a0)
    80000c36:	c399                	beqz	a5,80000c3c <pop_off+0x2c>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000c38:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000c3c:	60a2                	ld	ra,8(sp)
    80000c3e:	6402                	ld	s0,0(sp)
    80000c40:	0141                	addi	sp,sp,16
    80000c42:	8082                	ret
    panic("pop_off - interruptible");
    80000c44:	00006517          	auipc	a0,0x6
    80000c48:	40c50513          	addi	a0,a0,1036 # 80007050 <etext+0x50>
    80000c4c:	ba5ff0ef          	jal	800007f0 <panic>
    panic("pop_off");
    80000c50:	00006517          	auipc	a0,0x6
    80000c54:	41850513          	addi	a0,a0,1048 # 80007068 <etext+0x68>
    80000c58:	b99ff0ef          	jal	800007f0 <panic>

0000000080000c5c <release>:
{
    80000c5c:	1101                	addi	sp,sp,-32
    80000c5e:	ec06                	sd	ra,24(sp)
    80000c60:	e822                	sd	s0,16(sp)
    80000c62:	e426                	sd	s1,8(sp)
    80000c64:	1000                	addi	s0,sp,32
    80000c66:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000c68:	f09ff0ef          	jal	80000b70 <holding>
    80000c6c:	cd11                	beqz	a0,80000c88 <release+0x2c>
  lk->cpu = 0;
    80000c6e:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000c72:	0310000f          	fence	rw,w
    80000c76:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000c7a:	f97ff0ef          	jal	80000c10 <pop_off>
}
    80000c7e:	60e2                	ld	ra,24(sp)
    80000c80:	6442                	ld	s0,16(sp)
    80000c82:	64a2                	ld	s1,8(sp)
    80000c84:	6105                	addi	sp,sp,32
    80000c86:	8082                	ret
    panic("release");
    80000c88:	00006517          	auipc	a0,0x6
    80000c8c:	3e850513          	addi	a0,a0,1000 # 80007070 <etext+0x70>
    80000c90:	b61ff0ef          	jal	800007f0 <panic>

0000000080000c94 <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000c94:	1141                	addi	sp,sp,-16
    80000c96:	e422                	sd	s0,8(sp)
    80000c98:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000c9a:	ca19                	beqz	a2,80000cb0 <memset+0x1c>
    80000c9c:	87aa                	mv	a5,a0
    80000c9e:	1602                	slli	a2,a2,0x20
    80000ca0:	9201                	srli	a2,a2,0x20
    80000ca2:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000ca6:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000caa:	0785                	addi	a5,a5,1
    80000cac:	fee79de3          	bne	a5,a4,80000ca6 <memset+0x12>
  }
  return dst;
}
    80000cb0:	6422                	ld	s0,8(sp)
    80000cb2:	0141                	addi	sp,sp,16
    80000cb4:	8082                	ret

0000000080000cb6 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cb6:	1141                	addi	sp,sp,-16
    80000cb8:	e422                	sd	s0,8(sp)
    80000cba:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000cbc:	ca05                	beqz	a2,80000cec <memcmp+0x36>
    80000cbe:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000cc2:	1682                	slli	a3,a3,0x20
    80000cc4:	9281                	srli	a3,a3,0x20
    80000cc6:	0685                	addi	a3,a3,1
    80000cc8:	96aa                	add	a3,a3,a0
    if (*s1 != *s2)
    80000cca:	00054783          	lbu	a5,0(a0)
    80000cce:	0005c703          	lbu	a4,0(a1)
    80000cd2:	00e79863          	bne	a5,a4,80000ce2 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000cd6:	0505                	addi	a0,a0,1
    80000cd8:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000cda:	fed518e3          	bne	a0,a3,80000cca <memcmp+0x14>
  }

  return 0;
    80000cde:	4501                	li	a0,0
    80000ce0:	a019                	j	80000ce6 <memcmp+0x30>
      return *s1 - *s2;
    80000ce2:	40e7853b          	subw	a0,a5,a4
}
    80000ce6:	6422                	ld	s0,8(sp)
    80000ce8:	0141                	addi	sp,sp,16
    80000cea:	8082                	ret
  return 0;
    80000cec:	4501                	li	a0,0
    80000cee:	bfe5                	j	80000ce6 <memcmp+0x30>

0000000080000cf0 <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000cf0:	1141                	addi	sp,sp,-16
    80000cf2:	e422                	sd	s0,8(sp)
    80000cf4:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000cf6:	c205                	beqz	a2,80000d16 <memmove+0x26>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000cf8:	02a5e263          	bltu	a1,a0,80000d1c <memmove+0x2c>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000cfc:	1602                	slli	a2,a2,0x20
    80000cfe:	9201                	srli	a2,a2,0x20
    80000d00:	00c587b3          	add	a5,a1,a2
{
    80000d04:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d06:	0585                	addi	a1,a1,1
    80000d08:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdbae9>
    80000d0a:	fff5c683          	lbu	a3,-1(a1)
    80000d0e:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000d12:	feb79ae3          	bne	a5,a1,80000d06 <memmove+0x16>

  return dst;
}
    80000d16:	6422                	ld	s0,8(sp)
    80000d18:	0141                	addi	sp,sp,16
    80000d1a:	8082                	ret
  if (s < d && s + n > d) {
    80000d1c:	02061693          	slli	a3,a2,0x20
    80000d20:	9281                	srli	a3,a3,0x20
    80000d22:	00d58733          	add	a4,a1,a3
    80000d26:	fce57be3          	bgeu	a0,a4,80000cfc <memmove+0xc>
    d += n;
    80000d2a:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000d2c:	fff6079b          	addiw	a5,a2,-1
    80000d30:	1782                	slli	a5,a5,0x20
    80000d32:	9381                	srli	a5,a5,0x20
    80000d34:	fff7c793          	not	a5,a5
    80000d38:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d3a:	177d                	addi	a4,a4,-1
    80000d3c:	16fd                	addi	a3,a3,-1
    80000d3e:	00074603          	lbu	a2,0(a4)
    80000d42:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000d46:	fef71ae3          	bne	a4,a5,80000d3a <memmove+0x4a>
    80000d4a:	b7f1                	j	80000d16 <memmove+0x26>

0000000080000d4c <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000d4c:	1141                	addi	sp,sp,-16
    80000d4e:	e406                	sd	ra,8(sp)
    80000d50:	e022                	sd	s0,0(sp)
    80000d52:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000d54:	f9dff0ef          	jal	80000cf0 <memmove>
}
    80000d58:	60a2                	ld	ra,8(sp)
    80000d5a:	6402                	ld	s0,0(sp)
    80000d5c:	0141                	addi	sp,sp,16
    80000d5e:	8082                	ret

0000000080000d60 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d60:	1141                	addi	sp,sp,-16
    80000d62:	e422                	sd	s0,8(sp)
    80000d64:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000d66:	ce11                	beqz	a2,80000d82 <strncmp+0x22>
    80000d68:	00054783          	lbu	a5,0(a0)
    80000d6c:	cf89                	beqz	a5,80000d86 <strncmp+0x26>
    80000d6e:	0005c703          	lbu	a4,0(a1)
    80000d72:	00f71a63          	bne	a4,a5,80000d86 <strncmp+0x26>
    n--, p++, q++;
    80000d76:	367d                	addiw	a2,a2,-1
    80000d78:	0505                	addi	a0,a0,1
    80000d7a:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000d7c:	f675                	bnez	a2,80000d68 <strncmp+0x8>
  if (n == 0)
    return 0;
    80000d7e:	4501                	li	a0,0
    80000d80:	a801                	j	80000d90 <strncmp+0x30>
    80000d82:	4501                	li	a0,0
    80000d84:	a031                	j	80000d90 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000d86:	00054503          	lbu	a0,0(a0)
    80000d8a:	0005c783          	lbu	a5,0(a1)
    80000d8e:	9d1d                	subw	a0,a0,a5
}
    80000d90:	6422                	ld	s0,8(sp)
    80000d92:	0141                	addi	sp,sp,16
    80000d94:	8082                	ret

0000000080000d96 <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000d96:	1141                	addi	sp,sp,-16
    80000d98:	e422                	sd	s0,8(sp)
    80000d9a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000d9c:	87aa                	mv	a5,a0
    80000d9e:	86b2                	mv	a3,a2
    80000da0:	367d                	addiw	a2,a2,-1
    80000da2:	02d05563          	blez	a3,80000dcc <strncpy+0x36>
    80000da6:	0785                	addi	a5,a5,1
    80000da8:	0005c703          	lbu	a4,0(a1)
    80000dac:	fee78fa3          	sb	a4,-1(a5)
    80000db0:	0585                	addi	a1,a1,1
    80000db2:	f775                	bnez	a4,80000d9e <strncpy+0x8>
    ;
  while (n-- > 0)
    80000db4:	873e                	mv	a4,a5
    80000db6:	9fb5                	addw	a5,a5,a3
    80000db8:	37fd                	addiw	a5,a5,-1
    80000dba:	00c05963          	blez	a2,80000dcc <strncpy+0x36>
    *s++ = 0;
    80000dbe:	0705                	addi	a4,a4,1
    80000dc0:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000dc4:	40e786bb          	subw	a3,a5,a4
    80000dc8:	fed04be3          	bgtz	a3,80000dbe <strncpy+0x28>
  return os;
}
    80000dcc:	6422                	ld	s0,8(sp)
    80000dce:	0141                	addi	sp,sp,16
    80000dd0:	8082                	ret

0000000080000dd2 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000dd2:	1141                	addi	sp,sp,-16
    80000dd4:	e422                	sd	s0,8(sp)
    80000dd6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000dd8:	02c05363          	blez	a2,80000dfe <safestrcpy+0x2c>
    80000ddc:	fff6069b          	addiw	a3,a2,-1
    80000de0:	1682                	slli	a3,a3,0x20
    80000de2:	9281                	srli	a3,a3,0x20
    80000de4:	96ae                	add	a3,a3,a1
    80000de6:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000de8:	00d58963          	beq	a1,a3,80000dfa <safestrcpy+0x28>
    80000dec:	0585                	addi	a1,a1,1
    80000dee:	0785                	addi	a5,a5,1
    80000df0:	fff5c703          	lbu	a4,-1(a1)
    80000df4:	fee78fa3          	sb	a4,-1(a5)
    80000df8:	fb65                	bnez	a4,80000de8 <safestrcpy+0x16>
    ;
  *s = 0;
    80000dfa:	00078023          	sb	zero,0(a5)
  return os;
}
    80000dfe:	6422                	ld	s0,8(sp)
    80000e00:	0141                	addi	sp,sp,16
    80000e02:	8082                	ret

0000000080000e04 <strlen>:

int
strlen(const char *s)
{
    80000e04:	1141                	addi	sp,sp,-16
    80000e06:	e422                	sd	s0,8(sp)
    80000e08:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000e0a:	00054783          	lbu	a5,0(a0)
    80000e0e:	cf91                	beqz	a5,80000e2a <strlen+0x26>
    80000e10:	0505                	addi	a0,a0,1
    80000e12:	87aa                	mv	a5,a0
    80000e14:	86be                	mv	a3,a5
    80000e16:	0785                	addi	a5,a5,1
    80000e18:	fff7c703          	lbu	a4,-1(a5)
    80000e1c:	ff65                	bnez	a4,80000e14 <strlen+0x10>
    80000e1e:	40a6853b          	subw	a0,a3,a0
    80000e22:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000e24:	6422                	ld	s0,8(sp)
    80000e26:	0141                	addi	sp,sp,16
    80000e28:	8082                	ret
  for (n = 0; s[n]; n++)
    80000e2a:	4501                	li	a0,0
    80000e2c:	bfe5                	j	80000e24 <strlen+0x20>

0000000080000e2e <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e2e:	1141                	addi	sp,sp,-16
    80000e30:	e406                	sd	ra,8(sp)
    80000e32:	e022                	sd	s0,0(sp)
    80000e34:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000e36:	281000ef          	jal	800018b6 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000e3a:	00009717          	auipc	a4,0x9
    80000e3e:	3b670713          	addi	a4,a4,950 # 8000a1f0 <started>
  if (cpuid() == 0) {
    80000e42:	c51d                	beqz	a0,80000e70 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000e44:	431c                	lw	a5,0(a4)
    80000e46:	0230000f          	fence	r,rw
    80000e4a:	2781                	sext.w	a5,a5
    80000e4c:	dfe5                	beqz	a5,80000e44 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000e4e:	269000ef          	jal	800018b6 <cpuid>
    80000e52:	85aa                	mv	a1,a0
    80000e54:	00006517          	auipc	a0,0x6
    80000e58:	24450513          	addi	a0,a0,580 # 80007098 <etext+0x98>
    80000e5c:	eaeff0ef          	jal	8000050a <printk>
    kvminithart();  // turn on paging
    80000e60:	082000ef          	jal	80000ee2 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000e64:	5fa010ef          	jal	8000245e <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000e68:	770040ef          	jal	800055d8 <plicinithart>
  }

  scheduler();
    80000e6c:	6eb000ef          	jal	80001d56 <scheduler>
    consoleinit();
    80000e70:	dc4ff0ef          	jal	80000434 <consoleinit>
    printkinit();
    80000e74:	9b9ff0ef          	jal	8000082c <printkinit>
    printk("\n");
    80000e78:	00006517          	auipc	a0,0x6
    80000e7c:	20050513          	addi	a0,a0,512 # 80007078 <etext+0x78>
    80000e80:	e8aff0ef          	jal	8000050a <printk>
    printk("xv6 kernel is booting\n");
    80000e84:	00006517          	auipc	a0,0x6
    80000e88:	1fc50513          	addi	a0,a0,508 # 80007080 <etext+0x80>
    80000e8c:	e7eff0ef          	jal	8000050a <printk>
    printk("\n");
    80000e90:	00006517          	auipc	a0,0x6
    80000e94:	1e850513          	addi	a0,a0,488 # 80007078 <etext+0x78>
    80000e98:	e72ff0ef          	jal	8000050a <printk>
    kinit();            // physical page allocator
    80000e9c:	c3bff0ef          	jal	80000ad6 <kinit>
    kvminit();          // create kernel page table
    80000ea0:	2cc000ef          	jal	8000116c <kvminit>
    kvminithart();      // turn on paging
    80000ea4:	03e000ef          	jal	80000ee2 <kvminithart>
    procinit();         // process table
    80000ea8:	159000ef          	jal	80001800 <procinit>
    trapinit();         // trap vectors
    80000eac:	58e010ef          	jal	8000243a <trapinit>
    trapinithart();     // install kernel trap vector
    80000eb0:	5ae010ef          	jal	8000245e <trapinithart>
    plicinit();         // set up interrupt controller
    80000eb4:	70a040ef          	jal	800055be <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000eb8:	720040ef          	jal	800055d8 <plicinithart>
    binit();            // buffer cache
    80000ebc:	41d010ef          	jal	80002ad8 <binit>
    iinit();            // inode table
    80000ec0:	1a2020ef          	jal	80003062 <iinit>
    fileinit();         // file table
    80000ec4:	194030ef          	jal	80004058 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ec8:	009040ef          	jal	800056d0 <virtio_disk_init>
    userinit();         // first user process
    80000ecc:	4df000ef          	jal	80001baa <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000ed0:	00009797          	auipc	a5,0x9
    80000ed4:	32078793          	addi	a5,a5,800 # 8000a1f0 <started>
    80000ed8:	4705                	li	a4,1
    80000eda:	0310000f          	fence	rw,w
    80000ede:	c398                	sw	a4,0(a5)
    80000ee0:	b771                	j	80000e6c <main+0x3e>

0000000080000ee2 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000ee2:	1141                	addi	sp,sp,-16
    80000ee4:	e422                	sd	s0,8(sp)
    80000ee6:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000ee8:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000eec:	00009797          	auipc	a5,0x9
    80000ef0:	30c7b783          	ld	a5,780(a5) # 8000a1f8 <kernel_pagetable>
    80000ef4:	83b1                	srli	a5,a5,0xc
    80000ef6:	577d                	li	a4,-1
    80000ef8:	177e                	slli	a4,a4,0x3f
    80000efa:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000efc:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f00:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f04:	6422                	ld	s0,8(sp)
    80000f06:	0141                	addi	sp,sp,16
    80000f08:	8082                	ret

0000000080000f0a <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f0a:	7139                	addi	sp,sp,-64
    80000f0c:	fc06                	sd	ra,56(sp)
    80000f0e:	f822                	sd	s0,48(sp)
    80000f10:	f426                	sd	s1,40(sp)
    80000f12:	f04a                	sd	s2,32(sp)
    80000f14:	ec4e                	sd	s3,24(sp)
    80000f16:	e852                	sd	s4,16(sp)
    80000f18:	e456                	sd	s5,8(sp)
    80000f1a:	e05a                	sd	s6,0(sp)
    80000f1c:	0080                	addi	s0,sp,64
    80000f1e:	84aa                	mv	s1,a0
    80000f20:	89ae                	mv	s3,a1
    80000f22:	8ab2                	mv	s5,a2
  if (va >= MAXVA)
    80000f24:	57fd                	li	a5,-1
    80000f26:	83e9                	srli	a5,a5,0x1a
    80000f28:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000f2a:	4b31                	li	s6,12
  if (va >= MAXVA)
    80000f2c:	02b7fc63          	bgeu	a5,a1,80000f64 <walk+0x5a>
    panic("walk");
    80000f30:	00006517          	auipc	a0,0x6
    80000f34:	18050513          	addi	a0,a0,384 # 800070b0 <etext+0xb0>
    80000f38:	8b9ff0ef          	jal	800007f0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if (*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80000f3c:	060a8263          	beqz	s5,80000fa0 <walk+0x96>
    80000f40:	bcbff0ef          	jal	80000b0a <kalloc>
    80000f44:	84aa                	mv	s1,a0
    80000f46:	c139                	beqz	a0,80000f8c <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f48:	6605                	lui	a2,0x1
    80000f4a:	4581                	li	a1,0
    80000f4c:	d49ff0ef          	jal	80000c94 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f50:	00c4d793          	srli	a5,s1,0xc
    80000f54:	07aa                	slli	a5,a5,0xa
    80000f56:	0017e793          	ori	a5,a5,1
    80000f5a:	00f93023          	sd	a5,0(s2)
  for (int level = 2; level > 0; level--) {
    80000f5e:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdbadf>
    80000f60:	036a0063          	beq	s4,s6,80000f80 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f64:	0149d933          	srl	s2,s3,s4
    80000f68:	1ff97913          	andi	s2,s2,511
    80000f6c:	090e                	slli	s2,s2,0x3
    80000f6e:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000f70:	00093483          	ld	s1,0(s2)
    80000f74:	0014f793          	andi	a5,s1,1
    80000f78:	d3f1                	beqz	a5,80000f3c <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f7a:	80a9                	srli	s1,s1,0xa
    80000f7c:	04b2                	slli	s1,s1,0xc
    80000f7e:	b7c5                	j	80000f5e <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f80:	00c9d513          	srli	a0,s3,0xc
    80000f84:	1ff57513          	andi	a0,a0,511
    80000f88:	050e                	slli	a0,a0,0x3
    80000f8a:	9526                	add	a0,a0,s1
}
    80000f8c:	70e2                	ld	ra,56(sp)
    80000f8e:	7442                	ld	s0,48(sp)
    80000f90:	74a2                	ld	s1,40(sp)
    80000f92:	7902                	ld	s2,32(sp)
    80000f94:	69e2                	ld	s3,24(sp)
    80000f96:	6a42                	ld	s4,16(sp)
    80000f98:	6aa2                	ld	s5,8(sp)
    80000f9a:	6b02                	ld	s6,0(sp)
    80000f9c:	6121                	addi	sp,sp,64
    80000f9e:	8082                	ret
        return 0;
    80000fa0:	4501                	li	a0,0
    80000fa2:	b7ed                	j	80000f8c <walk+0x82>

0000000080000fa4 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80000fa4:	57fd                	li	a5,-1
    80000fa6:	83e9                	srli	a5,a5,0x1a
    80000fa8:	00b7f463          	bgeu	a5,a1,80000fb0 <walkaddr+0xc>
    return 0;
    80000fac:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000fae:	8082                	ret
{
    80000fb0:	1141                	addi	sp,sp,-16
    80000fb2:	e406                	sd	ra,8(sp)
    80000fb4:	e022                	sd	s0,0(sp)
    80000fb6:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fb8:	4601                	li	a2,0
    80000fba:	f51ff0ef          	jal	80000f0a <walk>
  if (pte == 0)
    80000fbe:	c105                	beqz	a0,80000fde <walkaddr+0x3a>
  if ((*pte & PTE_V) == 0)
    80000fc0:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80000fc2:	0117f693          	andi	a3,a5,17
    80000fc6:	4745                	li	a4,17
    return 0;
    80000fc8:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80000fca:	00e68663          	beq	a3,a4,80000fd6 <walkaddr+0x32>
}
    80000fce:	60a2                	ld	ra,8(sp)
    80000fd0:	6402                	ld	s0,0(sp)
    80000fd2:	0141                	addi	sp,sp,16
    80000fd4:	8082                	ret
  pa = PTE2PA(*pte);
    80000fd6:	83a9                	srli	a5,a5,0xa
    80000fd8:	00c79513          	slli	a0,a5,0xc
  return pa;
    80000fdc:	bfcd                	j	80000fce <walkaddr+0x2a>
    return 0;
    80000fde:	4501                	li	a0,0
    80000fe0:	b7fd                	j	80000fce <walkaddr+0x2a>

0000000080000fe2 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000fe2:	715d                	addi	sp,sp,-80
    80000fe4:	e486                	sd	ra,72(sp)
    80000fe6:	e0a2                	sd	s0,64(sp)
    80000fe8:	fc26                	sd	s1,56(sp)
    80000fea:	f84a                	sd	s2,48(sp)
    80000fec:	f44e                	sd	s3,40(sp)
    80000fee:	f052                	sd	s4,32(sp)
    80000ff0:	ec56                	sd	s5,24(sp)
    80000ff2:	e85a                	sd	s6,16(sp)
    80000ff4:	e45e                	sd	s7,8(sp)
    80000ff6:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80000ff8:	03459793          	slli	a5,a1,0x34
    80000ffc:	e7a9                	bnez	a5,80001046 <mappages+0x64>
    80000ffe:	8aaa                	mv	s5,a0
    80001000:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001002:	03461793          	slli	a5,a2,0x34
    80001006:	e7b1                	bnez	a5,80001052 <mappages+0x70>
    panic("mappages: size not aligned");

  if (size == 0)
    80001008:	ca39                	beqz	a2,8000105e <mappages+0x7c>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    8000100a:	77fd                	lui	a5,0xfffff
    8000100c:	963e                	add	a2,a2,a5
    8000100e:	00b609b3          	add	s3,a2,a1
  a = va;
    80001012:	892e                	mv	s2,a1
    80001014:	40b68a33          	sub	s4,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80001018:	6b85                	lui	s7,0x1
    8000101a:	014904b3          	add	s1,s2,s4
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000101e:	4605                	li	a2,1
    80001020:	85ca                	mv	a1,s2
    80001022:	8556                	mv	a0,s5
    80001024:	ee7ff0ef          	jal	80000f0a <walk>
    80001028:	c539                	beqz	a0,80001076 <mappages+0x94>
    if (*pte & PTE_V)
    8000102a:	611c                	ld	a5,0(a0)
    8000102c:	8b85                	andi	a5,a5,1
    8000102e:	ef95                	bnez	a5,8000106a <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001030:	80b1                	srli	s1,s1,0xc
    80001032:	04aa                	slli	s1,s1,0xa
    80001034:	0164e4b3          	or	s1,s1,s6
    80001038:	0014e493          	ori	s1,s1,1
    8000103c:	e104                	sd	s1,0(a0)
    if (a == last)
    8000103e:	05390863          	beq	s2,s3,8000108e <mappages+0xac>
    a += PGSIZE;
    80001042:	995e                	add	s2,s2,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001044:	bfd9                	j	8000101a <mappages+0x38>
    panic("mappages: va not aligned");
    80001046:	00006517          	auipc	a0,0x6
    8000104a:	07250513          	addi	a0,a0,114 # 800070b8 <etext+0xb8>
    8000104e:	fa2ff0ef          	jal	800007f0 <panic>
    panic("mappages: size not aligned");
    80001052:	00006517          	auipc	a0,0x6
    80001056:	08650513          	addi	a0,a0,134 # 800070d8 <etext+0xd8>
    8000105a:	f96ff0ef          	jal	800007f0 <panic>
    panic("mappages: size");
    8000105e:	00006517          	auipc	a0,0x6
    80001062:	09a50513          	addi	a0,a0,154 # 800070f8 <etext+0xf8>
    80001066:	f8aff0ef          	jal	800007f0 <panic>
      panic("mappages: remap");
    8000106a:	00006517          	auipc	a0,0x6
    8000106e:	09e50513          	addi	a0,a0,158 # 80007108 <etext+0x108>
    80001072:	f7eff0ef          	jal	800007f0 <panic>
      return -1;
    80001076:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001078:	60a6                	ld	ra,72(sp)
    8000107a:	6406                	ld	s0,64(sp)
    8000107c:	74e2                	ld	s1,56(sp)
    8000107e:	7942                	ld	s2,48(sp)
    80001080:	79a2                	ld	s3,40(sp)
    80001082:	7a02                	ld	s4,32(sp)
    80001084:	6ae2                	ld	s5,24(sp)
    80001086:	6b42                	ld	s6,16(sp)
    80001088:	6ba2                	ld	s7,8(sp)
    8000108a:	6161                	addi	sp,sp,80
    8000108c:	8082                	ret
  return 0;
    8000108e:	4501                	li	a0,0
    80001090:	b7e5                	j	80001078 <mappages+0x96>

0000000080001092 <kvmmap>:
{
    80001092:	1141                	addi	sp,sp,-16
    80001094:	e406                	sd	ra,8(sp)
    80001096:	e022                	sd	s0,0(sp)
    80001098:	0800                	addi	s0,sp,16
    8000109a:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    8000109c:	86b2                	mv	a3,a2
    8000109e:	863e                	mv	a2,a5
    800010a0:	f43ff0ef          	jal	80000fe2 <mappages>
    800010a4:	e509                	bnez	a0,800010ae <kvmmap+0x1c>
}
    800010a6:	60a2                	ld	ra,8(sp)
    800010a8:	6402                	ld	s0,0(sp)
    800010aa:	0141                	addi	sp,sp,16
    800010ac:	8082                	ret
    panic("kvmmap");
    800010ae:	00006517          	auipc	a0,0x6
    800010b2:	06a50513          	addi	a0,a0,106 # 80007118 <etext+0x118>
    800010b6:	f3aff0ef          	jal	800007f0 <panic>

00000000800010ba <kvmmake>:
{
    800010ba:	1101                	addi	sp,sp,-32
    800010bc:	ec06                	sd	ra,24(sp)
    800010be:	e822                	sd	s0,16(sp)
    800010c0:	e426                	sd	s1,8(sp)
    800010c2:	e04a                	sd	s2,0(sp)
    800010c4:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    800010c6:	a45ff0ef          	jal	80000b0a <kalloc>
    800010ca:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010cc:	6605                	lui	a2,0x1
    800010ce:	4581                	li	a1,0
    800010d0:	bc5ff0ef          	jal	80000c94 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010d4:	4719                	li	a4,6
    800010d6:	6685                	lui	a3,0x1
    800010d8:	10000637          	lui	a2,0x10000
    800010dc:	100005b7          	lui	a1,0x10000
    800010e0:	8526                	mv	a0,s1
    800010e2:	fb1ff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010e6:	4719                	li	a4,6
    800010e8:	6685                	lui	a3,0x1
    800010ea:	10001637          	lui	a2,0x10001
    800010ee:	100015b7          	lui	a1,0x10001
    800010f2:	8526                	mv	a0,s1
    800010f4:	f9fff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800010f8:	4719                	li	a4,6
    800010fa:	040006b7          	lui	a3,0x4000
    800010fe:	0c000637          	lui	a2,0xc000
    80001102:	0c0005b7          	lui	a1,0xc000
    80001106:	8526                	mv	a0,s1
    80001108:	f8bff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    8000110c:	00006917          	auipc	s2,0x6
    80001110:	ef490913          	addi	s2,s2,-268 # 80007000 <etext>
    80001114:	4729                	li	a4,10
    80001116:	80006697          	auipc	a3,0x80006
    8000111a:	eea68693          	addi	a3,a3,-278 # 7000 <_entry-0x7fff9000>
    8000111e:	4605                	li	a2,1
    80001120:	067e                	slli	a2,a2,0x1f
    80001122:	85b2                	mv	a1,a2
    80001124:	8526                	mv	a0,s1
    80001126:	f6dff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    8000112a:	46c5                	li	a3,17
    8000112c:	06ee                	slli	a3,a3,0x1b
    8000112e:	4719                	li	a4,6
    80001130:	412686b3          	sub	a3,a3,s2
    80001134:	864a                	mv	a2,s2
    80001136:	85ca                	mv	a1,s2
    80001138:	8526                	mv	a0,s1
    8000113a:	f59ff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000113e:	4729                	li	a4,10
    80001140:	6685                	lui	a3,0x1
    80001142:	00005617          	auipc	a2,0x5
    80001146:	ebe60613          	addi	a2,a2,-322 # 80006000 <_trampoline>
    8000114a:	040005b7          	lui	a1,0x4000
    8000114e:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001150:	05b2                	slli	a1,a1,0xc
    80001152:	8526                	mv	a0,s1
    80001154:	f3fff0ef          	jal	80001092 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001158:	8526                	mv	a0,s1
    8000115a:	60e000ef          	jal	80001768 <proc_mapstacks>
}
    8000115e:	8526                	mv	a0,s1
    80001160:	60e2                	ld	ra,24(sp)
    80001162:	6442                	ld	s0,16(sp)
    80001164:	64a2                	ld	s1,8(sp)
    80001166:	6902                	ld	s2,0(sp)
    80001168:	6105                	addi	sp,sp,32
    8000116a:	8082                	ret

000000008000116c <kvminit>:
{
    8000116c:	1141                	addi	sp,sp,-16
    8000116e:	e406                	sd	ra,8(sp)
    80001170:	e022                	sd	s0,0(sp)
    80001172:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001174:	f47ff0ef          	jal	800010ba <kvmmake>
    80001178:	00009797          	auipc	a5,0x9
    8000117c:	08a7b023          	sd	a0,128(a5) # 8000a1f8 <kernel_pagetable>
}
    80001180:	60a2                	ld	ra,8(sp)
    80001182:	6402                	ld	s0,0(sp)
    80001184:	0141                	addi	sp,sp,16
    80001186:	8082                	ret

0000000080001188 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001188:	1101                	addi	sp,sp,-32
    8000118a:	ec06                	sd	ra,24(sp)
    8000118c:	e822                	sd	s0,16(sp)
    8000118e:	e426                	sd	s1,8(sp)
    80001190:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001192:	979ff0ef          	jal	80000b0a <kalloc>
    80001196:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001198:	c509                	beqz	a0,800011a2 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000119a:	6605                	lui	a2,0x1
    8000119c:	4581                	li	a1,0
    8000119e:	af7ff0ef          	jal	80000c94 <memset>
  return pagetable;
}
    800011a2:	8526                	mv	a0,s1
    800011a4:	60e2                	ld	ra,24(sp)
    800011a6:	6442                	ld	s0,16(sp)
    800011a8:	64a2                	ld	s1,8(sp)
    800011aa:	6105                	addi	sp,sp,32
    800011ac:	8082                	ret

00000000800011ae <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800011ae:	7139                	addi	sp,sp,-64
    800011b0:	fc06                	sd	ra,56(sp)
    800011b2:	f822                	sd	s0,48(sp)
    800011b4:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800011b6:	03459793          	slli	a5,a1,0x34
    800011ba:	e38d                	bnez	a5,800011dc <uvmunmap+0x2e>
    800011bc:	f04a                	sd	s2,32(sp)
    800011be:	ec4e                	sd	s3,24(sp)
    800011c0:	e852                	sd	s4,16(sp)
    800011c2:	e456                	sd	s5,8(sp)
    800011c4:	e05a                	sd	s6,0(sp)
    800011c6:	8a2a                	mv	s4,a0
    800011c8:	892e                	mv	s2,a1
    800011ca:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800011cc:	0632                	slli	a2,a2,0xc
    800011ce:	00b609b3          	add	s3,a2,a1
    800011d2:	6b05                	lui	s6,0x1
    800011d4:	0535f963          	bgeu	a1,s3,80001226 <uvmunmap+0x78>
    800011d8:	f426                	sd	s1,40(sp)
    800011da:	a015                	j	800011fe <uvmunmap+0x50>
    800011dc:	f426                	sd	s1,40(sp)
    800011de:	f04a                	sd	s2,32(sp)
    800011e0:	ec4e                	sd	s3,24(sp)
    800011e2:	e852                	sd	s4,16(sp)
    800011e4:	e456                	sd	s5,8(sp)
    800011e6:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800011e8:	00006517          	auipc	a0,0x6
    800011ec:	f3850513          	addi	a0,a0,-200 # 80007120 <etext+0x120>
    800011f0:	e00ff0ef          	jal	800007f0 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    800011f4:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800011f8:	995a                	add	s2,s2,s6
    800011fa:	03397563          	bgeu	s2,s3,80001224 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800011fe:	4601                	li	a2,0
    80001200:	85ca                	mv	a1,s2
    80001202:	8552                	mv	a0,s4
    80001204:	d07ff0ef          	jal	80000f0a <walk>
    80001208:	84aa                	mv	s1,a0
    8000120a:	d57d                	beqz	a0,800011f8 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    8000120c:	611c                	ld	a5,0(a0)
    8000120e:	0017f713          	andi	a4,a5,1
    80001212:	d37d                	beqz	a4,800011f8 <uvmunmap+0x4a>
    if (do_free) {
    80001214:	fe0a80e3          	beqz	s5,800011f4 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001218:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    8000121a:	00c79513          	slli	a0,a5,0xc
    8000121e:	80bff0ef          	jal	80000a28 <kfree>
    80001222:	bfc9                	j	800011f4 <uvmunmap+0x46>
    80001224:	74a2                	ld	s1,40(sp)
    80001226:	7902                	ld	s2,32(sp)
    80001228:	69e2                	ld	s3,24(sp)
    8000122a:	6a42                	ld	s4,16(sp)
    8000122c:	6aa2                	ld	s5,8(sp)
    8000122e:	6b02                	ld	s6,0(sp)
  }
}
    80001230:	70e2                	ld	ra,56(sp)
    80001232:	7442                	ld	s0,48(sp)
    80001234:	6121                	addi	sp,sp,64
    80001236:	8082                	ret

0000000080001238 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001238:	1101                	addi	sp,sp,-32
    8000123a:	ec06                	sd	ra,24(sp)
    8000123c:	e822                	sd	s0,16(sp)
    8000123e:	e426                	sd	s1,8(sp)
    80001240:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    80001242:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    80001244:	00b67d63          	bgeu	a2,a1,8000125e <uvmdealloc+0x26>
    80001248:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    8000124a:	6785                	lui	a5,0x1
    8000124c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000124e:	00f60733          	add	a4,a2,a5
    80001252:	76fd                	lui	a3,0xfffff
    80001254:	8f75                	and	a4,a4,a3
    80001256:	97ae                	add	a5,a5,a1
    80001258:	8ff5                	and	a5,a5,a3
    8000125a:	00f76863          	bltu	a4,a5,8000126a <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    8000125e:	8526                	mv	a0,s1
    80001260:	60e2                	ld	ra,24(sp)
    80001262:	6442                	ld	s0,16(sp)
    80001264:	64a2                	ld	s1,8(sp)
    80001266:	6105                	addi	sp,sp,32
    80001268:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000126a:	8f99                	sub	a5,a5,a4
    8000126c:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000126e:	4685                	li	a3,1
    80001270:	0007861b          	sext.w	a2,a5
    80001274:	85ba                	mv	a1,a4
    80001276:	f39ff0ef          	jal	800011ae <uvmunmap>
    8000127a:	b7d5                	j	8000125e <uvmdealloc+0x26>

000000008000127c <uvmalloc>:
  if (newsz < oldsz)
    8000127c:	08b66f63          	bltu	a2,a1,8000131a <uvmalloc+0x9e>
{
    80001280:	7139                	addi	sp,sp,-64
    80001282:	fc06                	sd	ra,56(sp)
    80001284:	f822                	sd	s0,48(sp)
    80001286:	ec4e                	sd	s3,24(sp)
    80001288:	e852                	sd	s4,16(sp)
    8000128a:	e456                	sd	s5,8(sp)
    8000128c:	0080                	addi	s0,sp,64
    8000128e:	8aaa                	mv	s5,a0
    80001290:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001292:	6785                	lui	a5,0x1
    80001294:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001296:	95be                	add	a1,a1,a5
    80001298:	77fd                	lui	a5,0xfffff
    8000129a:	00f5f9b3          	and	s3,a1,a5
  for (a = oldsz; a < newsz; a += PGSIZE) {
    8000129e:	08c9f063          	bgeu	s3,a2,8000131e <uvmalloc+0xa2>
    800012a2:	f426                	sd	s1,40(sp)
    800012a4:	f04a                	sd	s2,32(sp)
    800012a6:	e05a                	sd	s6,0(sp)
    800012a8:	894e                	mv	s2,s3
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800012aa:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800012ae:	85dff0ef          	jal	80000b0a <kalloc>
    800012b2:	84aa                	mv	s1,a0
    if (mem == 0) {
    800012b4:	c515                	beqz	a0,800012e0 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800012b6:	6605                	lui	a2,0x1
    800012b8:	4581                	li	a1,0
    800012ba:	9dbff0ef          	jal	80000c94 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800012be:	875a                	mv	a4,s6
    800012c0:	86a6                	mv	a3,s1
    800012c2:	6605                	lui	a2,0x1
    800012c4:	85ca                	mv	a1,s2
    800012c6:	8556                	mv	a0,s5
    800012c8:	d1bff0ef          	jal	80000fe2 <mappages>
    800012cc:	e915                	bnez	a0,80001300 <uvmalloc+0x84>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800012ce:	6785                	lui	a5,0x1
    800012d0:	993e                	add	s2,s2,a5
    800012d2:	fd496ee3          	bltu	s2,s4,800012ae <uvmalloc+0x32>
  return newsz;
    800012d6:	8552                	mv	a0,s4
    800012d8:	74a2                	ld	s1,40(sp)
    800012da:	7902                	ld	s2,32(sp)
    800012dc:	6b02                	ld	s6,0(sp)
    800012de:	a811                	j	800012f2 <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    800012e0:	864e                	mv	a2,s3
    800012e2:	85ca                	mv	a1,s2
    800012e4:	8556                	mv	a0,s5
    800012e6:	f53ff0ef          	jal	80001238 <uvmdealloc>
      return 0;
    800012ea:	4501                	li	a0,0
    800012ec:	74a2                	ld	s1,40(sp)
    800012ee:	7902                	ld	s2,32(sp)
    800012f0:	6b02                	ld	s6,0(sp)
}
    800012f2:	70e2                	ld	ra,56(sp)
    800012f4:	7442                	ld	s0,48(sp)
    800012f6:	69e2                	ld	s3,24(sp)
    800012f8:	6a42                	ld	s4,16(sp)
    800012fa:	6aa2                	ld	s5,8(sp)
    800012fc:	6121                	addi	sp,sp,64
    800012fe:	8082                	ret
      kfree(mem);
    80001300:	8526                	mv	a0,s1
    80001302:	f26ff0ef          	jal	80000a28 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001306:	864e                	mv	a2,s3
    80001308:	85ca                	mv	a1,s2
    8000130a:	8556                	mv	a0,s5
    8000130c:	f2dff0ef          	jal	80001238 <uvmdealloc>
      return 0;
    80001310:	4501                	li	a0,0
    80001312:	74a2                	ld	s1,40(sp)
    80001314:	7902                	ld	s2,32(sp)
    80001316:	6b02                	ld	s6,0(sp)
    80001318:	bfe9                	j	800012f2 <uvmalloc+0x76>
    return oldsz;
    8000131a:	852e                	mv	a0,a1
}
    8000131c:	8082                	ret
  return newsz;
    8000131e:	8532                	mv	a0,a2
    80001320:	bfc9                	j	800012f2 <uvmalloc+0x76>

0000000080001322 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001322:	7179                	addi	sp,sp,-48
    80001324:	f406                	sd	ra,40(sp)
    80001326:	f022                	sd	s0,32(sp)
    80001328:	ec26                	sd	s1,24(sp)
    8000132a:	e84a                	sd	s2,16(sp)
    8000132c:	e44e                	sd	s3,8(sp)
    8000132e:	e052                	sd	s4,0(sp)
    80001330:	1800                	addi	s0,sp,48
    80001332:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    80001334:	84aa                	mv	s1,a0
    80001336:	6905                	lui	s2,0x1
    80001338:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    8000133a:	4985                	li	s3,1
    8000133c:	a819                	j	80001352 <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000133e:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001340:	00c79513          	slli	a0,a5,0xc
    80001344:	fdfff0ef          	jal	80001322 <freewalk>
      pagetable[i] = 0;
    80001348:	0004b023          	sd	zero,0(s1)
  for (int i = 0; i < 512; i++) {
    8000134c:	04a1                	addi	s1,s1,8
    8000134e:	01248f63          	beq	s1,s2,8000136c <freewalk+0x4a>
    pte_t pte = pagetable[i];
    80001352:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001354:	00f7f713          	andi	a4,a5,15
    80001358:	ff3703e3          	beq	a4,s3,8000133e <freewalk+0x1c>
    } else if (pte & PTE_V) {
    8000135c:	8b85                	andi	a5,a5,1
    8000135e:	d7fd                	beqz	a5,8000134c <freewalk+0x2a>
      panic("freewalk: leaf");
    80001360:	00006517          	auipc	a0,0x6
    80001364:	dd850513          	addi	a0,a0,-552 # 80007138 <etext+0x138>
    80001368:	c88ff0ef          	jal	800007f0 <panic>
    }
  }
  kfree((void *)pagetable);
    8000136c:	8552                	mv	a0,s4
    8000136e:	ebaff0ef          	jal	80000a28 <kfree>
}
    80001372:	70a2                	ld	ra,40(sp)
    80001374:	7402                	ld	s0,32(sp)
    80001376:	64e2                	ld	s1,24(sp)
    80001378:	6942                	ld	s2,16(sp)
    8000137a:	69a2                	ld	s3,8(sp)
    8000137c:	6a02                	ld	s4,0(sp)
    8000137e:	6145                	addi	sp,sp,48
    80001380:	8082                	ret

0000000080001382 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001382:	1101                	addi	sp,sp,-32
    80001384:	ec06                	sd	ra,24(sp)
    80001386:	e822                	sd	s0,16(sp)
    80001388:	e426                	sd	s1,8(sp)
    8000138a:	1000                	addi	s0,sp,32
    8000138c:	84aa                	mv	s1,a0
  if (sz > 0)
    8000138e:	e989                	bnez	a1,800013a0 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001390:	8526                	mv	a0,s1
    80001392:	f91ff0ef          	jal	80001322 <freewalk>
}
    80001396:	60e2                	ld	ra,24(sp)
    80001398:	6442                	ld	s0,16(sp)
    8000139a:	64a2                	ld	s1,8(sp)
    8000139c:	6105                	addi	sp,sp,32
    8000139e:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    800013a0:	6785                	lui	a5,0x1
    800013a2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013a4:	95be                	add	a1,a1,a5
    800013a6:	4685                	li	a3,1
    800013a8:	00c5d613          	srli	a2,a1,0xc
    800013ac:	4581                	li	a1,0
    800013ae:	e01ff0ef          	jal	800011ae <uvmunmap>
    800013b2:	bff9                	j	80001390 <uvmfree+0xe>

00000000800013b4 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    800013b4:	ce49                	beqz	a2,8000144e <uvmcopy+0x9a>
{
    800013b6:	715d                	addi	sp,sp,-80
    800013b8:	e486                	sd	ra,72(sp)
    800013ba:	e0a2                	sd	s0,64(sp)
    800013bc:	fc26                	sd	s1,56(sp)
    800013be:	f84a                	sd	s2,48(sp)
    800013c0:	f44e                	sd	s3,40(sp)
    800013c2:	f052                	sd	s4,32(sp)
    800013c4:	ec56                	sd	s5,24(sp)
    800013c6:	e85a                	sd	s6,16(sp)
    800013c8:	e45e                	sd	s7,8(sp)
    800013ca:	0880                	addi	s0,sp,80
    800013cc:	8aaa                	mv	s5,a0
    800013ce:	8b2e                	mv	s6,a1
    800013d0:	8a32                	mv	s4,a2
  for (i = 0; i < sz; i += PGSIZE) {
    800013d2:	4481                	li	s1,0
    800013d4:	a029                	j	800013de <uvmcopy+0x2a>
    800013d6:	6785                	lui	a5,0x1
    800013d8:	94be                	add	s1,s1,a5
    800013da:	0544fe63          	bgeu	s1,s4,80001436 <uvmcopy+0x82>
    if ((pte = walk(old, i, 0)) == 0)
    800013de:	4601                	li	a2,0
    800013e0:	85a6                	mv	a1,s1
    800013e2:	8556                	mv	a0,s5
    800013e4:	b27ff0ef          	jal	80000f0a <walk>
    800013e8:	d57d                	beqz	a0,800013d6 <uvmcopy+0x22>
      continue; // page table entry hasn't been allocated
    if ((*pte & PTE_V) == 0)
    800013ea:	6118                	ld	a4,0(a0)
    800013ec:	00177793          	andi	a5,a4,1
    800013f0:	d3fd                	beqz	a5,800013d6 <uvmcopy+0x22>
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    800013f2:	00a75593          	srli	a1,a4,0xa
    800013f6:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    800013fa:	3ff77913          	andi	s2,a4,1023
    if ((mem = kalloc()) == 0)
    800013fe:	f0cff0ef          	jal	80000b0a <kalloc>
    80001402:	89aa                	mv	s3,a0
    80001404:	c105                	beqz	a0,80001424 <uvmcopy+0x70>
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    80001406:	6605                	lui	a2,0x1
    80001408:	85de                	mv	a1,s7
    8000140a:	8e7ff0ef          	jal	80000cf0 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    8000140e:	874a                	mv	a4,s2
    80001410:	86ce                	mv	a3,s3
    80001412:	6605                	lui	a2,0x1
    80001414:	85a6                	mv	a1,s1
    80001416:	855a                	mv	a0,s6
    80001418:	bcbff0ef          	jal	80000fe2 <mappages>
    8000141c:	dd4d                	beqz	a0,800013d6 <uvmcopy+0x22>
      kfree(mem);
    8000141e:	854e                	mv	a0,s3
    80001420:	e08ff0ef          	jal	80000a28 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001424:	4685                	li	a3,1
    80001426:	00c4d613          	srli	a2,s1,0xc
    8000142a:	4581                	li	a1,0
    8000142c:	855a                	mv	a0,s6
    8000142e:	d81ff0ef          	jal	800011ae <uvmunmap>
  return -1;
    80001432:	557d                	li	a0,-1
    80001434:	a011                	j	80001438 <uvmcopy+0x84>
  return 0;
    80001436:	4501                	li	a0,0
}
    80001438:	60a6                	ld	ra,72(sp)
    8000143a:	6406                	ld	s0,64(sp)
    8000143c:	74e2                	ld	s1,56(sp)
    8000143e:	7942                	ld	s2,48(sp)
    80001440:	79a2                	ld	s3,40(sp)
    80001442:	7a02                	ld	s4,32(sp)
    80001444:	6ae2                	ld	s5,24(sp)
    80001446:	6b42                	ld	s6,16(sp)
    80001448:	6ba2                	ld	s7,8(sp)
    8000144a:	6161                	addi	sp,sp,80
    8000144c:	8082                	ret
  return 0;
    8000144e:	4501                	li	a0,0
}
    80001450:	8082                	ret

0000000080001452 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001452:	1141                	addi	sp,sp,-16
    80001454:	e406                	sd	ra,8(sp)
    80001456:	e022                	sd	s0,0(sp)
    80001458:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    8000145a:	4601                	li	a2,0
    8000145c:	aafff0ef          	jal	80000f0a <walk>
  if (pte == 0)
    80001460:	c901                	beqz	a0,80001470 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001462:	611c                	ld	a5,0(a0)
    80001464:	9bbd                	andi	a5,a5,-17
    80001466:	e11c                	sd	a5,0(a0)
}
    80001468:	60a2                	ld	ra,8(sp)
    8000146a:	6402                	ld	s0,0(sp)
    8000146c:	0141                	addi	sp,sp,16
    8000146e:	8082                	ret
    panic("uvmclear");
    80001470:	00006517          	auipc	a0,0x6
    80001474:	cd850513          	addi	a0,a0,-808 # 80007148 <etext+0x148>
    80001478:	b78ff0ef          	jal	800007f0 <panic>

000000008000147c <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    8000147c:	1141                	addi	sp,sp,-16
    8000147e:	e406                	sd	ra,8(sp)
    80001480:	e022                	sd	s0,0(sp)
    80001482:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001484:	4601                	li	a2,0
    80001486:	a85ff0ef          	jal	80000f0a <walk>
  if (pte == 0) {
    8000148a:	c519                	beqz	a0,80001498 <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V) {
    8000148c:	6108                	ld	a0,0(a0)
    8000148e:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001490:	60a2                	ld	ra,8(sp)
    80001492:	6402                	ld	s0,0(sp)
    80001494:	0141                	addi	sp,sp,16
    80001496:	8082                	ret
    return 0;
    80001498:	4501                	li	a0,0
    8000149a:	bfdd                	j	80001490 <ismapped+0x14>

000000008000149c <vmfault>:
{
    8000149c:	7179                	addi	sp,sp,-48
    8000149e:	f406                	sd	ra,40(sp)
    800014a0:	f022                	sd	s0,32(sp)
    800014a2:	e44e                	sd	s3,8(sp)
    800014a4:	1800                	addi	s0,sp,48
    return 0;
    800014a6:	4981                	li	s3,0
  if (va >= psz)
    800014a8:	00b66863          	bltu	a2,a1,800014b8 <vmfault+0x1c>
}
    800014ac:	854e                	mv	a0,s3
    800014ae:	70a2                	ld	ra,40(sp)
    800014b0:	7402                	ld	s0,32(sp)
    800014b2:	69a2                	ld	s3,8(sp)
    800014b4:	6145                	addi	sp,sp,48
    800014b6:	8082                	ret
    800014b8:	ec26                	sd	s1,24(sp)
    800014ba:	e84a                	sd	s2,16(sp)
    800014bc:	892a                	mv	s2,a0
  va = PGROUNDDOWN(va);
    800014be:	77fd                	lui	a5,0xfffff
    800014c0:	00f674b3          	and	s1,a2,a5
  if (ismapped(pagetable, va)) {
    800014c4:	85a6                	mv	a1,s1
    800014c6:	fb7ff0ef          	jal	8000147c <ismapped>
    return 0;
    800014ca:	4981                	li	s3,0
  if (ismapped(pagetable, va)) {
    800014cc:	c501                	beqz	a0,800014d4 <vmfault+0x38>
    800014ce:	64e2                	ld	s1,24(sp)
    800014d0:	6942                	ld	s2,16(sp)
    800014d2:	bfe9                	j	800014ac <vmfault+0x10>
    800014d4:	e052                	sd	s4,0(sp)
  mem = (uint64)kalloc();
    800014d6:	e34ff0ef          	jal	80000b0a <kalloc>
    800014da:	8a2a                	mv	s4,a0
  if (mem == 0)
    800014dc:	c915                	beqz	a0,80001510 <vmfault+0x74>
  mem = (uint64)kalloc();
    800014de:	89aa                	mv	s3,a0
  memset((void *)mem, 0, PGSIZE);
    800014e0:	6605                	lui	a2,0x1
    800014e2:	4581                	li	a1,0
    800014e4:	fb0ff0ef          	jal	80000c94 <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    800014e8:	4759                	li	a4,22
    800014ea:	86d2                	mv	a3,s4
    800014ec:	6605                	lui	a2,0x1
    800014ee:	85a6                	mv	a1,s1
    800014f0:	854a                	mv	a0,s2
    800014f2:	af1ff0ef          	jal	80000fe2 <mappages>
    800014f6:	e509                	bnez	a0,80001500 <vmfault+0x64>
    800014f8:	64e2                	ld	s1,24(sp)
    800014fa:	6942                	ld	s2,16(sp)
    800014fc:	6a02                	ld	s4,0(sp)
    800014fe:	b77d                	j	800014ac <vmfault+0x10>
    kfree((void *)mem);
    80001500:	8552                	mv	a0,s4
    80001502:	d26ff0ef          	jal	80000a28 <kfree>
    return 0;
    80001506:	4981                	li	s3,0
    80001508:	64e2                	ld	s1,24(sp)
    8000150a:	6942                	ld	s2,16(sp)
    8000150c:	6a02                	ld	s4,0(sp)
    8000150e:	bf79                	j	800014ac <vmfault+0x10>
    80001510:	64e2                	ld	s1,24(sp)
    80001512:	6942                	ld	s2,16(sp)
    80001514:	6a02                	ld	s4,0(sp)
    80001516:	bf59                	j	800014ac <vmfault+0x10>

0000000080001518 <copyout>:
  while (len > 0) {
    80001518:	c745                	beqz	a4,800015c0 <copyout+0xa8>
{
    8000151a:	7159                	addi	sp,sp,-112
    8000151c:	f486                	sd	ra,104(sp)
    8000151e:	f0a2                	sd	s0,96(sp)
    80001520:	eca6                	sd	s1,88(sp)
    80001522:	e0d2                	sd	s4,64(sp)
    80001524:	f85a                	sd	s6,48(sp)
    80001526:	f45e                	sd	s7,40(sp)
    80001528:	f062                	sd	s8,32(sp)
    8000152a:	e46e                	sd	s11,8(sp)
    8000152c:	1880                	addi	s0,sp,112
    8000152e:	8c2a                	mv	s8,a0
    80001530:	8dae                	mv	s11,a1
    80001532:	8b32                	mv	s6,a2
    80001534:	8bb6                	mv	s7,a3
    80001536:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(dstva);
    80001538:	74fd                	lui	s1,0xfffff
    8000153a:	8cf1                	and	s1,s1,a2
    if (va0 >= MAXVA)
    8000153c:	57fd                	li	a5,-1
    8000153e:	83e9                	srli	a5,a5,0x1a
    80001540:	0897e263          	bltu	a5,s1,800015c4 <copyout+0xac>
    80001544:	e8ca                	sd	s2,80(sp)
    80001546:	e4ce                	sd	s3,72(sp)
    80001548:	fc56                	sd	s5,56(sp)
    8000154a:	ec66                	sd	s9,24(sp)
    8000154c:	e86a                	sd	s10,16(sp)
    8000154e:	6d05                	lui	s10,0x1
    80001550:	8cbe                	mv	s9,a5
    80001552:	a015                	j	80001576 <copyout+0x5e>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001554:	409b0533          	sub	a0,s6,s1
    80001558:	0009861b          	sext.w	a2,s3
    8000155c:	85de                	mv	a1,s7
    8000155e:	954a                	add	a0,a0,s2
    80001560:	f90ff0ef          	jal	80000cf0 <memmove>
    len -= n;
    80001564:	413a0a33          	sub	s4,s4,s3
    src += n;
    80001568:	9bce                	add	s7,s7,s3
  while (len > 0) {
    8000156a:	040a0463          	beqz	s4,800015b2 <copyout+0x9a>
    if (va0 >= MAXVA)
    8000156e:	055ced63          	bltu	s9,s5,800015c8 <copyout+0xb0>
    80001572:	84d6                	mv	s1,s5
    80001574:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    80001576:	85a6                	mv	a1,s1
    80001578:	8562                	mv	a0,s8
    8000157a:	a2bff0ef          	jal	80000fa4 <walkaddr>
    8000157e:	892a                	mv	s2,a0
    if (pa0 == 0) {
    80001580:	e909                	bnez	a0,80001592 <copyout+0x7a>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    80001582:	4681                	li	a3,0
    80001584:	8626                	mv	a2,s1
    80001586:	85ee                	mv	a1,s11
    80001588:	8562                	mv	a0,s8
    8000158a:	f13ff0ef          	jal	8000149c <vmfault>
    8000158e:	892a                	mv	s2,a0
    80001590:	c139                	beqz	a0,800015d6 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    80001592:	4601                	li	a2,0
    80001594:	85a6                	mv	a1,s1
    80001596:	8562                	mv	a0,s8
    80001598:	973ff0ef          	jal	80000f0a <walk>
    if ((*pte & PTE_W) == 0)
    8000159c:	611c                	ld	a5,0(a0)
    8000159e:	8b91                	andi	a5,a5,4
    800015a0:	c3b1                	beqz	a5,800015e4 <copyout+0xcc>
    n = PGSIZE - (dstva - va0);
    800015a2:	01a48ab3          	add	s5,s1,s10
    800015a6:	416a89b3          	sub	s3,s5,s6
    if (n > len)
    800015aa:	fb3a75e3          	bgeu	s4,s3,80001554 <copyout+0x3c>
    800015ae:	89d2                	mv	s3,s4
    800015b0:	b755                	j	80001554 <copyout+0x3c>
  return 0;
    800015b2:	4501                	li	a0,0
    800015b4:	6946                	ld	s2,80(sp)
    800015b6:	69a6                	ld	s3,72(sp)
    800015b8:	7ae2                	ld	s5,56(sp)
    800015ba:	6ce2                	ld	s9,24(sp)
    800015bc:	6d42                	ld	s10,16(sp)
    800015be:	a80d                	j	800015f0 <copyout+0xd8>
    800015c0:	4501                	li	a0,0
}
    800015c2:	8082                	ret
      return -1;
    800015c4:	557d                	li	a0,-1
    800015c6:	a02d                	j	800015f0 <copyout+0xd8>
    800015c8:	557d                	li	a0,-1
    800015ca:	6946                	ld	s2,80(sp)
    800015cc:	69a6                	ld	s3,72(sp)
    800015ce:	7ae2                	ld	s5,56(sp)
    800015d0:	6ce2                	ld	s9,24(sp)
    800015d2:	6d42                	ld	s10,16(sp)
    800015d4:	a831                	j	800015f0 <copyout+0xd8>
        return -1;
    800015d6:	557d                	li	a0,-1
    800015d8:	6946                	ld	s2,80(sp)
    800015da:	69a6                	ld	s3,72(sp)
    800015dc:	7ae2                	ld	s5,56(sp)
    800015de:	6ce2                	ld	s9,24(sp)
    800015e0:	6d42                	ld	s10,16(sp)
    800015e2:	a039                	j	800015f0 <copyout+0xd8>
      return -1;
    800015e4:	557d                	li	a0,-1
    800015e6:	6946                	ld	s2,80(sp)
    800015e8:	69a6                	ld	s3,72(sp)
    800015ea:	7ae2                	ld	s5,56(sp)
    800015ec:	6ce2                	ld	s9,24(sp)
    800015ee:	6d42                	ld	s10,16(sp)
}
    800015f0:	70a6                	ld	ra,104(sp)
    800015f2:	7406                	ld	s0,96(sp)
    800015f4:	64e6                	ld	s1,88(sp)
    800015f6:	6a06                	ld	s4,64(sp)
    800015f8:	7b42                	ld	s6,48(sp)
    800015fa:	7ba2                	ld	s7,40(sp)
    800015fc:	7c02                	ld	s8,32(sp)
    800015fe:	6da2                	ld	s11,8(sp)
    80001600:	6165                	addi	sp,sp,112
    80001602:	8082                	ret

0000000080001604 <copyin>:
  while (len > 0) {
    80001604:	cb49                	beqz	a4,80001696 <copyin+0x92>
{
    80001606:	711d                	addi	sp,sp,-96
    80001608:	ec86                	sd	ra,88(sp)
    8000160a:	e8a2                	sd	s0,80(sp)
    8000160c:	e4a6                	sd	s1,72(sp)
    8000160e:	e0ca                	sd	s2,64(sp)
    80001610:	fc4e                	sd	s3,56(sp)
    80001612:	f852                	sd	s4,48(sp)
    80001614:	f456                	sd	s5,40(sp)
    80001616:	f05a                	sd	s6,32(sp)
    80001618:	ec5e                	sd	s7,24(sp)
    8000161a:	e862                	sd	s8,16(sp)
    8000161c:	e466                	sd	s9,8(sp)
    8000161e:	1080                	addi	s0,sp,96
    80001620:	8baa                	mv	s7,a0
    80001622:	8cae                	mv	s9,a1
    80001624:	8ab2                	mv	s5,a2
    80001626:	8936                	mv	s2,a3
    80001628:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000162a:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    8000162c:	6b05                	lui	s6,0x1
    8000162e:	a035                	j	8000165a <copyin+0x56>
    80001630:	412984b3          	sub	s1,s3,s2
    80001634:	94da                	add	s1,s1,s6
    if (n > len)
    80001636:	009a7363          	bgeu	s4,s1,8000163c <copyin+0x38>
    8000163a:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    8000163c:	413905b3          	sub	a1,s2,s3
    80001640:	0004861b          	sext.w	a2,s1
    80001644:	95aa                	add	a1,a1,a0
    80001646:	8556                	mv	a0,s5
    80001648:	ea8ff0ef          	jal	80000cf0 <memmove>
    len -= n;
    8000164c:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001650:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80001652:	01698933          	add	s2,s3,s6
  while (len > 0) {
    80001656:	020a0263          	beqz	s4,8000167a <copyin+0x76>
    va0 = PGROUNDDOWN(srcva);
    8000165a:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    8000165e:	85ce                	mv	a1,s3
    80001660:	855e                	mv	a0,s7
    80001662:	943ff0ef          	jal	80000fa4 <walkaddr>
    if (pa0 == 0) {
    80001666:	f569                	bnez	a0,80001630 <copyin+0x2c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001668:	4685                	li	a3,1
    8000166a:	864e                	mv	a2,s3
    8000166c:	85e6                	mv	a1,s9
    8000166e:	855e                	mv	a0,s7
    80001670:	e2dff0ef          	jal	8000149c <vmfault>
    80001674:	fd55                	bnez	a0,80001630 <copyin+0x2c>
        return -1;
    80001676:	557d                	li	a0,-1
    80001678:	a011                	j	8000167c <copyin+0x78>
  return 0;
    8000167a:	4501                	li	a0,0
}
    8000167c:	60e6                	ld	ra,88(sp)
    8000167e:	6446                	ld	s0,80(sp)
    80001680:	64a6                	ld	s1,72(sp)
    80001682:	6906                	ld	s2,64(sp)
    80001684:	79e2                	ld	s3,56(sp)
    80001686:	7a42                	ld	s4,48(sp)
    80001688:	7aa2                	ld	s5,40(sp)
    8000168a:	7b02                	ld	s6,32(sp)
    8000168c:	6be2                	ld	s7,24(sp)
    8000168e:	6c42                	ld	s8,16(sp)
    80001690:	6ca2                	ld	s9,8(sp)
    80001692:	6125                	addi	sp,sp,96
    80001694:	8082                	ret
  return 0;
    80001696:	4501                	li	a0,0
}
    80001698:	8082                	ret

000000008000169a <copyinstr>:
  while (got_null == 0 && max > 0) {
    8000169a:	c371                	beqz	a4,8000175e <copyinstr+0xc4>
{
    8000169c:	715d                	addi	sp,sp,-80
    8000169e:	e486                	sd	ra,72(sp)
    800016a0:	e0a2                	sd	s0,64(sp)
    800016a2:	fc26                	sd	s1,56(sp)
    800016a4:	f84a                	sd	s2,48(sp)
    800016a6:	f44e                	sd	s3,40(sp)
    800016a8:	f052                	sd	s4,32(sp)
    800016aa:	ec56                	sd	s5,24(sp)
    800016ac:	e85a                	sd	s6,16(sp)
    800016ae:	e45e                	sd	s7,8(sp)
    800016b0:	e062                	sd	s8,0(sp)
    800016b2:	0880                	addi	s0,sp,80
    800016b4:	8a2a                	mv	s4,a0
    800016b6:	8b2e                	mv	s6,a1
    800016b8:	8bb2                	mv	s7,a2
    800016ba:	8c36                	mv	s8,a3
    800016bc:	893a                	mv	s2,a4
    va0 = PGROUNDDOWN(srcva);
    800016be:	7afd                	lui	s5,0xfffff
    n = PGSIZE - (srcva - va0);
    800016c0:	6985                	lui	s3,0x1
    800016c2:	a0b1                	j	8000170e <copyinstr+0x74>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016c4:	4685                	li	a3,1
    800016c6:	8626                	mv	a2,s1
    800016c8:	85da                	mv	a1,s6
    800016ca:	8552                	mv	a0,s4
    800016cc:	dd1ff0ef          	jal	8000149c <vmfault>
    800016d0:	e531                	bnez	a0,8000171c <copyinstr+0x82>
        return -1;
    800016d2:	557d                	li	a0,-1
    800016d4:	a039                	j	800016e2 <copyinstr+0x48>
        *dst = '\0';
    800016d6:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffdbae8>
    800016da:	4785                	li	a5,1
  if (got_null) {
    800016dc:	37fd                	addiw	a5,a5,-1
    800016de:	0007851b          	sext.w	a0,a5
}
    800016e2:	60a6                	ld	ra,72(sp)
    800016e4:	6406                	ld	s0,64(sp)
    800016e6:	74e2                	ld	s1,56(sp)
    800016e8:	7942                	ld	s2,48(sp)
    800016ea:	79a2                	ld	s3,40(sp)
    800016ec:	7a02                	ld	s4,32(sp)
    800016ee:	6ae2                	ld	s5,24(sp)
    800016f0:	6b42                	ld	s6,16(sp)
    800016f2:	6ba2                	ld	s7,8(sp)
    800016f4:	6c02                	ld	s8,0(sp)
    800016f6:	6161                	addi	sp,sp,80
    800016f8:	8082                	ret
    800016fa:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    800016fe:	972a                	add	a4,a4,a0
      --max;
    80001700:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    80001704:	01348c33          	add	s8,s1,s3
  while (got_null == 0 && max > 0) {
    80001708:	04e58563          	beq	a1,a4,80001752 <copyinstr+0xb8>
{
    8000170c:	8bbe                	mv	s7,a5
    va0 = PGROUNDDOWN(srcva);
    8000170e:	015c74b3          	and	s1,s8,s5
    pa0 = walkaddr(pagetable, va0);
    80001712:	85a6                	mv	a1,s1
    80001714:	8552                	mv	a0,s4
    80001716:	88fff0ef          	jal	80000fa4 <walkaddr>
    if (pa0 == 0) {
    8000171a:	d54d                	beqz	a0,800016c4 <copyinstr+0x2a>
    n = PGSIZE - (srcva - va0);
    8000171c:	41848633          	sub	a2,s1,s8
    80001720:	964e                	add	a2,a2,s3
    if (n > max)
    80001722:	00c97363          	bgeu	s2,a2,80001728 <copyinstr+0x8e>
    80001726:	864a                	mv	a2,s2
    char *p = (char *)(pa0 + (srcva - va0));
    80001728:	409c0c33          	sub	s8,s8,s1
    8000172c:	9c2a                	add	s8,s8,a0
    while (n > 0) {
    8000172e:	c605                	beqz	a2,80001756 <copyinstr+0xbc>
    80001730:	87de                	mv	a5,s7
    80001732:	855e                	mv	a0,s7
      if (*p == '\0') {
    80001734:	417c0733          	sub	a4,s8,s7
    while (n > 0) {
    80001738:	965e                	add	a2,a2,s7
    8000173a:	85be                	mv	a1,a5
      if (*p == '\0') {
    8000173c:	00f706b3          	add	a3,a4,a5
    80001740:	0006c683          	lbu	a3,0(a3) # fffffffffffff000 <end+0xffffffff7ffdbae8>
    80001744:	dac9                	beqz	a3,800016d6 <copyinstr+0x3c>
        *dst = *p;
    80001746:	00d78023          	sb	a3,0(a5)
      dst++;
    8000174a:	0785                	addi	a5,a5,1
    while (n > 0) {
    8000174c:	fec797e3          	bne	a5,a2,8000173a <copyinstr+0xa0>
    80001750:	b76d                	j	800016fa <copyinstr+0x60>
    80001752:	4781                	li	a5,0
    80001754:	b761                	j	800016dc <copyinstr+0x42>
    srcva = va0 + PGSIZE;
    80001756:	6c05                	lui	s8,0x1
    80001758:	9c26                	add	s8,s8,s1
    8000175a:	87de                	mv	a5,s7
    8000175c:	bf45                	j	8000170c <copyinstr+0x72>
  int got_null = 0;
    8000175e:	4781                	li	a5,0
  if (got_null) {
    80001760:	37fd                	addiw	a5,a5,-1
    80001762:	0007851b          	sext.w	a0,a5
}
    80001766:	8082                	ret

0000000080001768 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001768:	7139                	addi	sp,sp,-64
    8000176a:	fc06                	sd	ra,56(sp)
    8000176c:	f822                	sd	s0,48(sp)
    8000176e:	f426                	sd	s1,40(sp)
    80001770:	f04a                	sd	s2,32(sp)
    80001772:	ec4e                	sd	s3,24(sp)
    80001774:	e852                	sd	s4,16(sp)
    80001776:	e456                	sd	s5,8(sp)
    80001778:	e05a                	sd	s6,0(sp)
    8000177a:	0080                	addi	s0,sp,64
    8000177c:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000177e:	00011497          	auipc	s1,0x11
    80001782:	fba48493          	addi	s1,s1,-70 # 80012738 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001786:	8b26                	mv	s6,s1
    80001788:	04fa5937          	lui	s2,0x4fa5
    8000178c:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    80001790:	0932                	slli	s2,s2,0xc
    80001792:	fa590913          	addi	s2,s2,-91
    80001796:	0932                	slli	s2,s2,0xc
    80001798:	fa590913          	addi	s2,s2,-91
    8000179c:	0932                	slli	s2,s2,0xc
    8000179e:	fa590913          	addi	s2,s2,-91
    800017a2:	040009b7          	lui	s3,0x4000
    800017a6:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800017a8:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800017aa:	00017a97          	auipc	s5,0x17
    800017ae:	98ea8a93          	addi	s5,s5,-1650 # 80018138 <tickslock>
    char *pa = kalloc();
    800017b2:	b58ff0ef          	jal	80000b0a <kalloc>
    800017b6:	862a                	mv	a2,a0
    if (pa == 0)
    800017b8:	cd15                	beqz	a0,800017f4 <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int)(p - proc));
    800017ba:	416485b3          	sub	a1,s1,s6
    800017be:	858d                	srai	a1,a1,0x3
    800017c0:	032585b3          	mul	a1,a1,s2
    800017c4:	2585                	addiw	a1,a1,1
    800017c6:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800017ca:	4719                	li	a4,6
    800017cc:	6685                	lui	a3,0x1
    800017ce:	40b985b3          	sub	a1,s3,a1
    800017d2:	8552                	mv	a0,s4
    800017d4:	8bfff0ef          	jal	80001092 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    800017d8:	16848493          	addi	s1,s1,360
    800017dc:	fd549be3          	bne	s1,s5,800017b2 <proc_mapstacks+0x4a>
  }
}
    800017e0:	70e2                	ld	ra,56(sp)
    800017e2:	7442                	ld	s0,48(sp)
    800017e4:	74a2                	ld	s1,40(sp)
    800017e6:	7902                	ld	s2,32(sp)
    800017e8:	69e2                	ld	s3,24(sp)
    800017ea:	6a42                	ld	s4,16(sp)
    800017ec:	6aa2                	ld	s5,8(sp)
    800017ee:	6b02                	ld	s6,0(sp)
    800017f0:	6121                	addi	sp,sp,64
    800017f2:	8082                	ret
      panic("kalloc");
    800017f4:	00006517          	auipc	a0,0x6
    800017f8:	96450513          	addi	a0,a0,-1692 # 80007158 <etext+0x158>
    800017fc:	ff5fe0ef          	jal	800007f0 <panic>

0000000080001800 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001800:	7139                	addi	sp,sp,-64
    80001802:	fc06                	sd	ra,56(sp)
    80001804:	f822                	sd	s0,48(sp)
    80001806:	f426                	sd	s1,40(sp)
    80001808:	f04a                	sd	s2,32(sp)
    8000180a:	ec4e                	sd	s3,24(sp)
    8000180c:	e852                	sd	s4,16(sp)
    8000180e:	e456                	sd	s5,8(sp)
    80001810:	e05a                	sd	s6,0(sp)
    80001812:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    80001814:	00006597          	auipc	a1,0x6
    80001818:	94c58593          	addi	a1,a1,-1716 # 80007160 <etext+0x160>
    8000181c:	00011517          	auipc	a0,0x11
    80001820:	aec50513          	addi	a0,a0,-1300 # 80012308 <pid_lock>
    80001824:	b36ff0ef          	jal	80000b5a <initlock>
  initlock(&wait_lock, "wait_lock");
    80001828:	00006597          	auipc	a1,0x6
    8000182c:	94058593          	addi	a1,a1,-1728 # 80007168 <etext+0x168>
    80001830:	00011517          	auipc	a0,0x11
    80001834:	af050513          	addi	a0,a0,-1296 # 80012320 <wait_lock>
    80001838:	b22ff0ef          	jal	80000b5a <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000183c:	00011497          	auipc	s1,0x11
    80001840:	efc48493          	addi	s1,s1,-260 # 80012738 <proc>
    initlock(&p->lock, "proc");
    80001844:	00006b17          	auipc	s6,0x6
    80001848:	934b0b13          	addi	s6,s6,-1740 # 80007178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    8000184c:	8aa6                	mv	s5,s1
    8000184e:	04fa5937          	lui	s2,0x4fa5
    80001852:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    80001856:	0932                	slli	s2,s2,0xc
    80001858:	fa590913          	addi	s2,s2,-91
    8000185c:	0932                	slli	s2,s2,0xc
    8000185e:	fa590913          	addi	s2,s2,-91
    80001862:	0932                	slli	s2,s2,0xc
    80001864:	fa590913          	addi	s2,s2,-91
    80001868:	040009b7          	lui	s3,0x4000
    8000186c:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000186e:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001870:	00017a17          	auipc	s4,0x17
    80001874:	8c8a0a13          	addi	s4,s4,-1848 # 80018138 <tickslock>
    initlock(&p->lock, "proc");
    80001878:	85da                	mv	a1,s6
    8000187a:	8526                	mv	a0,s1
    8000187c:	adeff0ef          	jal	80000b5a <initlock>
    p->state = UNUSED;
    80001880:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001884:	415487b3          	sub	a5,s1,s5
    80001888:	878d                	srai	a5,a5,0x3
    8000188a:	032787b3          	mul	a5,a5,s2
    8000188e:	2785                	addiw	a5,a5,1
    80001890:	00d7979b          	slliw	a5,a5,0xd
    80001894:	40f987b3          	sub	a5,s3,a5
    80001898:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    8000189a:	16848493          	addi	s1,s1,360
    8000189e:	fd449de3          	bne	s1,s4,80001878 <procinit+0x78>
  }
}
    800018a2:	70e2                	ld	ra,56(sp)
    800018a4:	7442                	ld	s0,48(sp)
    800018a6:	74a2                	ld	s1,40(sp)
    800018a8:	7902                	ld	s2,32(sp)
    800018aa:	69e2                	ld	s3,24(sp)
    800018ac:	6a42                	ld	s4,16(sp)
    800018ae:	6aa2                	ld	s5,8(sp)
    800018b0:	6b02                	ld	s6,0(sp)
    800018b2:	6121                	addi	sp,sp,64
    800018b4:	8082                	ret

00000000800018b6 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800018b6:	1141                	addi	sp,sp,-16
    800018b8:	e422                	sd	s0,8(sp)
    800018ba:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    800018bc:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800018be:	2501                	sext.w	a0,a0
    800018c0:	6422                	ld	s0,8(sp)
    800018c2:	0141                	addi	sp,sp,16
    800018c4:	8082                	ret

00000000800018c6 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    800018c6:	1141                	addi	sp,sp,-16
    800018c8:	e422                	sd	s0,8(sp)
    800018ca:	0800                	addi	s0,sp,16
    800018cc:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800018ce:	2781                	sext.w	a5,a5
    800018d0:	079e                	slli	a5,a5,0x7
  return c;
}
    800018d2:	00011517          	auipc	a0,0x11
    800018d6:	a6650513          	addi	a0,a0,-1434 # 80012338 <cpus>
    800018da:	953e                	add	a0,a0,a5
    800018dc:	6422                	ld	s0,8(sp)
    800018de:	0141                	addi	sp,sp,16
    800018e0:	8082                	ret

00000000800018e2 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    800018e2:	1101                	addi	sp,sp,-32
    800018e4:	ec06                	sd	ra,24(sp)
    800018e6:	e822                	sd	s0,16(sp)
    800018e8:	e426                	sd	s1,8(sp)
    800018ea:	1000                	addi	s0,sp,32
  push_off();
    800018ec:	aaeff0ef          	jal	80000b9a <push_off>
    800018f0:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    800018f2:	2781                	sext.w	a5,a5
    800018f4:	079e                	slli	a5,a5,0x7
    800018f6:	00011717          	auipc	a4,0x11
    800018fa:	a1270713          	addi	a4,a4,-1518 # 80012308 <pid_lock>
    800018fe:	97ba                	add	a5,a5,a4
    80001900:	7b84                	ld	s1,48(a5)
  pop_off();
    80001902:	b0eff0ef          	jal	80000c10 <pop_off>
  return p;
}
    80001906:	8526                	mv	a0,s1
    80001908:	60e2                	ld	ra,24(sp)
    8000190a:	6442                	ld	s0,16(sp)
    8000190c:	64a2                	ld	s1,8(sp)
    8000190e:	6105                	addi	sp,sp,32
    80001910:	8082                	ret

0000000080001912 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001912:	7179                	addi	sp,sp,-48
    80001914:	f406                	sd	ra,40(sp)
    80001916:	f022                	sd	s0,32(sp)
    80001918:	ec26                	sd	s1,24(sp)
    8000191a:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    8000191c:	fc7ff0ef          	jal	800018e2 <myproc>
    80001920:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001922:	b3aff0ef          	jal	80000c5c <release>

  if (first) {
    80001926:	00009797          	auipc	a5,0x9
    8000192a:	88a7a783          	lw	a5,-1910(a5) # 8000a1b0 <first.1>
    8000192e:	cb9d                	beqz	a5,80001964 <forkret+0x52>
    first = 0;
    80001930:	00009797          	auipc	a5,0x9
    80001934:	8807a023          	sw	zero,-1920(a5) # 8000a1b0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001938:	4505                	li	a0,1
    8000193a:	42d010ef          	jal	80003566 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    8000193e:	00006517          	auipc	a0,0x6
    80001942:	84250513          	addi	a0,a0,-1982 # 80007180 <etext+0x180>
    80001946:	fca43823          	sd	a0,-48(s0)
    8000194a:	fc043c23          	sd	zero,-40(s0)
    8000194e:	fd040593          	addi	a1,s0,-48
    80001952:	61d020ef          	jal	8000476e <kexec>
    80001956:	6cbc                	ld	a5,88(s1)
    80001958:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    8000195a:	6cbc                	ld	a5,88(s1)
    8000195c:	7bb8                	ld	a4,112(a5)
    8000195e:	57fd                	li	a5,-1
    80001960:	02f70d63          	beq	a4,a5,8000199a <forkret+0x88>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001964:	313000ef          	jal	80002476 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001968:	68a8                	ld	a0,80(s1)
    8000196a:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    8000196c:	04000737          	lui	a4,0x4000
    80001970:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001972:	0732                	slli	a4,a4,0xc
    80001974:	00004797          	auipc	a5,0x4
    80001978:	72878793          	addi	a5,a5,1832 # 8000609c <userret>
    8000197c:	00004697          	auipc	a3,0x4
    80001980:	68468693          	addi	a3,a3,1668 # 80006000 <_trampoline>
    80001984:	8f95                	sub	a5,a5,a3
    80001986:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001988:	577d                	li	a4,-1
    8000198a:	177e                	slli	a4,a4,0x3f
    8000198c:	8d59                	or	a0,a0,a4
    8000198e:	9782                	jalr	a5
}
    80001990:	70a2                	ld	ra,40(sp)
    80001992:	7402                	ld	s0,32(sp)
    80001994:	64e2                	ld	s1,24(sp)
    80001996:	6145                	addi	sp,sp,48
    80001998:	8082                	ret
      panic("exec");
    8000199a:	00005517          	auipc	a0,0x5
    8000199e:	7ee50513          	addi	a0,a0,2030 # 80007188 <etext+0x188>
    800019a2:	e4ffe0ef          	jal	800007f0 <panic>

00000000800019a6 <allocpid>:
{
    800019a6:	1101                	addi	sp,sp,-32
    800019a8:	ec06                	sd	ra,24(sp)
    800019aa:	e822                	sd	s0,16(sp)
    800019ac:	e426                	sd	s1,8(sp)
    800019ae:	e04a                	sd	s2,0(sp)
    800019b0:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800019b2:	00011917          	auipc	s2,0x11
    800019b6:	95690913          	addi	s2,s2,-1706 # 80012308 <pid_lock>
    800019ba:	854a                	mv	a0,s2
    800019bc:	a14ff0ef          	jal	80000bd0 <acquire>
  pid = nextpid;
    800019c0:	00008797          	auipc	a5,0x8
    800019c4:	7f478793          	addi	a5,a5,2036 # 8000a1b4 <nextpid>
    800019c8:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800019ca:	0014871b          	addiw	a4,s1,1
    800019ce:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800019d0:	854a                	mv	a0,s2
    800019d2:	a8aff0ef          	jal	80000c5c <release>
}
    800019d6:	8526                	mv	a0,s1
    800019d8:	60e2                	ld	ra,24(sp)
    800019da:	6442                	ld	s0,16(sp)
    800019dc:	64a2                	ld	s1,8(sp)
    800019de:	6902                	ld	s2,0(sp)
    800019e0:	6105                	addi	sp,sp,32
    800019e2:	8082                	ret

00000000800019e4 <proc_pagetable>:
{
    800019e4:	1101                	addi	sp,sp,-32
    800019e6:	ec06                	sd	ra,24(sp)
    800019e8:	e822                	sd	s0,16(sp)
    800019ea:	e426                	sd	s1,8(sp)
    800019ec:	e04a                	sd	s2,0(sp)
    800019ee:	1000                	addi	s0,sp,32
    800019f0:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800019f2:	f96ff0ef          	jal	80001188 <uvmcreate>
    800019f6:	84aa                	mv	s1,a0
  if (pagetable == 0)
    800019f8:	cd05                	beqz	a0,80001a30 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    800019fa:	4729                	li	a4,10
    800019fc:	00004697          	auipc	a3,0x4
    80001a00:	60468693          	addi	a3,a3,1540 # 80006000 <_trampoline>
    80001a04:	6605                	lui	a2,0x1
    80001a06:	040005b7          	lui	a1,0x4000
    80001a0a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a0c:	05b2                	slli	a1,a1,0xc
    80001a0e:	dd4ff0ef          	jal	80000fe2 <mappages>
    80001a12:	02054663          	bltz	a0,80001a3e <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001a16:	4719                	li	a4,6
    80001a18:	05893683          	ld	a3,88(s2)
    80001a1c:	6605                	lui	a2,0x1
    80001a1e:	020005b7          	lui	a1,0x2000
    80001a22:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a24:	05b6                	slli	a1,a1,0xd
    80001a26:	8526                	mv	a0,s1
    80001a28:	dbaff0ef          	jal	80000fe2 <mappages>
    80001a2c:	00054f63          	bltz	a0,80001a4a <proc_pagetable+0x66>
}
    80001a30:	8526                	mv	a0,s1
    80001a32:	60e2                	ld	ra,24(sp)
    80001a34:	6442                	ld	s0,16(sp)
    80001a36:	64a2                	ld	s1,8(sp)
    80001a38:	6902                	ld	s2,0(sp)
    80001a3a:	6105                	addi	sp,sp,32
    80001a3c:	8082                	ret
    uvmfree(pagetable, 0);
    80001a3e:	4581                	li	a1,0
    80001a40:	8526                	mv	a0,s1
    80001a42:	941ff0ef          	jal	80001382 <uvmfree>
    return 0;
    80001a46:	4481                	li	s1,0
    80001a48:	b7e5                	j	80001a30 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a4a:	4681                	li	a3,0
    80001a4c:	4605                	li	a2,1
    80001a4e:	040005b7          	lui	a1,0x4000
    80001a52:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a54:	05b2                	slli	a1,a1,0xc
    80001a56:	8526                	mv	a0,s1
    80001a58:	f56ff0ef          	jal	800011ae <uvmunmap>
    uvmfree(pagetable, 0);
    80001a5c:	4581                	li	a1,0
    80001a5e:	8526                	mv	a0,s1
    80001a60:	923ff0ef          	jal	80001382 <uvmfree>
    return 0;
    80001a64:	4481                	li	s1,0
    80001a66:	b7e9                	j	80001a30 <proc_pagetable+0x4c>

0000000080001a68 <proc_freepagetable>:
{
    80001a68:	1101                	addi	sp,sp,-32
    80001a6a:	ec06                	sd	ra,24(sp)
    80001a6c:	e822                	sd	s0,16(sp)
    80001a6e:	e426                	sd	s1,8(sp)
    80001a70:	e04a                	sd	s2,0(sp)
    80001a72:	1000                	addi	s0,sp,32
    80001a74:	84aa                	mv	s1,a0
    80001a76:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a78:	4681                	li	a3,0
    80001a7a:	4605                	li	a2,1
    80001a7c:	040005b7          	lui	a1,0x4000
    80001a80:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a82:	05b2                	slli	a1,a1,0xc
    80001a84:	f2aff0ef          	jal	800011ae <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001a88:	4681                	li	a3,0
    80001a8a:	4605                	li	a2,1
    80001a8c:	020005b7          	lui	a1,0x2000
    80001a90:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a92:	05b6                	slli	a1,a1,0xd
    80001a94:	8526                	mv	a0,s1
    80001a96:	f18ff0ef          	jal	800011ae <uvmunmap>
  uvmfree(pagetable, sz);
    80001a9a:	85ca                	mv	a1,s2
    80001a9c:	8526                	mv	a0,s1
    80001a9e:	8e5ff0ef          	jal	80001382 <uvmfree>
}
    80001aa2:	60e2                	ld	ra,24(sp)
    80001aa4:	6442                	ld	s0,16(sp)
    80001aa6:	64a2                	ld	s1,8(sp)
    80001aa8:	6902                	ld	s2,0(sp)
    80001aaa:	6105                	addi	sp,sp,32
    80001aac:	8082                	ret

0000000080001aae <freeproc>:
{
    80001aae:	1101                	addi	sp,sp,-32
    80001ab0:	ec06                	sd	ra,24(sp)
    80001ab2:	e822                	sd	s0,16(sp)
    80001ab4:	e426                	sd	s1,8(sp)
    80001ab6:	1000                	addi	s0,sp,32
    80001ab8:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001aba:	6d28                	ld	a0,88(a0)
    80001abc:	c119                	beqz	a0,80001ac2 <freeproc+0x14>
    kfree((void *)p->trapframe);
    80001abe:	f6bfe0ef          	jal	80000a28 <kfree>
  p->trapframe = 0;
    80001ac2:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001ac6:	68a8                	ld	a0,80(s1)
    80001ac8:	c501                	beqz	a0,80001ad0 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001aca:	64ac                	ld	a1,72(s1)
    80001acc:	f9dff0ef          	jal	80001a68 <proc_freepagetable>
  p->pagetable = 0;
    80001ad0:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001ad4:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001ad8:	0204a823          	sw	zero,48(s1)
  p->name[0] = 0;
    80001adc:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001ae0:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001ae4:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001ae8:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001aec:	0004ac23          	sw	zero,24(s1)
}
    80001af0:	60e2                	ld	ra,24(sp)
    80001af2:	6442                	ld	s0,16(sp)
    80001af4:	64a2                	ld	s1,8(sp)
    80001af6:	6105                	addi	sp,sp,32
    80001af8:	8082                	ret

0000000080001afa <allocproc>:
{
    80001afa:	1101                	addi	sp,sp,-32
    80001afc:	ec06                	sd	ra,24(sp)
    80001afe:	e822                	sd	s0,16(sp)
    80001b00:	e426                	sd	s1,8(sp)
    80001b02:	e04a                	sd	s2,0(sp)
    80001b04:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b06:	00011497          	auipc	s1,0x11
    80001b0a:	c3248493          	addi	s1,s1,-974 # 80012738 <proc>
    80001b0e:	00016917          	auipc	s2,0x16
    80001b12:	62a90913          	addi	s2,s2,1578 # 80018138 <tickslock>
    acquire(&p->lock);
    80001b16:	8526                	mv	a0,s1
    80001b18:	8b8ff0ef          	jal	80000bd0 <acquire>
    if (p->state == UNUSED) {
    80001b1c:	4c9c                	lw	a5,24(s1)
    80001b1e:	cb91                	beqz	a5,80001b32 <allocproc+0x38>
      release(&p->lock);
    80001b20:	8526                	mv	a0,s1
    80001b22:	93aff0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b26:	16848493          	addi	s1,s1,360
    80001b2a:	ff2496e3          	bne	s1,s2,80001b16 <allocproc+0x1c>
  return 0;
    80001b2e:	4481                	li	s1,0
    80001b30:	a0b1                	j	80001b7c <allocproc+0x82>
  p->pid = allocpid();
    80001b32:	e75ff0ef          	jal	800019a6 <allocpid>
    80001b36:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001b38:	4785                	li	a5,1
    80001b3a:	cc9c                	sw	a5,24(s1)
  p->ctime = ticks;
    80001b3c:	00008797          	auipc	a5,0x8
    80001b40:	6cc7a783          	lw	a5,1740(a5) # 8000a208 <ticks>
    80001b44:	d8dc                	sw	a5,52(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001b46:	fc5fe0ef          	jal	80000b0a <kalloc>
    80001b4a:	892a                	mv	s2,a0
    80001b4c:	eca8                	sd	a0,88(s1)
    80001b4e:	cd15                	beqz	a0,80001b8a <allocproc+0x90>
  p->pagetable = proc_pagetable(p);
    80001b50:	8526                	mv	a0,s1
    80001b52:	e93ff0ef          	jal	800019e4 <proc_pagetable>
    80001b56:	892a                	mv	s2,a0
    80001b58:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001b5a:	c121                	beqz	a0,80001b9a <allocproc+0xa0>
  memset(&p->context, 0, sizeof(p->context));
    80001b5c:	07000613          	li	a2,112
    80001b60:	4581                	li	a1,0
    80001b62:	06048513          	addi	a0,s1,96
    80001b66:	92eff0ef          	jal	80000c94 <memset>
  p->context.ra = (uint64)forkret;
    80001b6a:	00000797          	auipc	a5,0x0
    80001b6e:	da878793          	addi	a5,a5,-600 # 80001912 <forkret>
    80001b72:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001b74:	60bc                	ld	a5,64(s1)
    80001b76:	6705                	lui	a4,0x1
    80001b78:	97ba                	add	a5,a5,a4
    80001b7a:	f4bc                	sd	a5,104(s1)
}
    80001b7c:	8526                	mv	a0,s1
    80001b7e:	60e2                	ld	ra,24(sp)
    80001b80:	6442                	ld	s0,16(sp)
    80001b82:	64a2                	ld	s1,8(sp)
    80001b84:	6902                	ld	s2,0(sp)
    80001b86:	6105                	addi	sp,sp,32
    80001b88:	8082                	ret
    freeproc(p);
    80001b8a:	8526                	mv	a0,s1
    80001b8c:	f23ff0ef          	jal	80001aae <freeproc>
    release(&p->lock);
    80001b90:	8526                	mv	a0,s1
    80001b92:	8caff0ef          	jal	80000c5c <release>
    return 0;
    80001b96:	84ca                	mv	s1,s2
    80001b98:	b7d5                	j	80001b7c <allocproc+0x82>
    freeproc(p);
    80001b9a:	8526                	mv	a0,s1
    80001b9c:	f13ff0ef          	jal	80001aae <freeproc>
    release(&p->lock);
    80001ba0:	8526                	mv	a0,s1
    80001ba2:	8baff0ef          	jal	80000c5c <release>
    return 0;
    80001ba6:	84ca                	mv	s1,s2
    80001ba8:	bfd1                	j	80001b7c <allocproc+0x82>

0000000080001baa <userinit>:
{
    80001baa:	1101                	addi	sp,sp,-32
    80001bac:	ec06                	sd	ra,24(sp)
    80001bae:	e822                	sd	s0,16(sp)
    80001bb0:	e426                	sd	s1,8(sp)
    80001bb2:	1000                	addi	s0,sp,32
  p = allocproc();
    80001bb4:	f47ff0ef          	jal	80001afa <allocproc>
    80001bb8:	84aa                	mv	s1,a0
  initproc = p;
    80001bba:	00008797          	auipc	a5,0x8
    80001bbe:	64a7b323          	sd	a0,1606(a5) # 8000a200 <initproc>
  p->cwd = namei("/");
    80001bc2:	00005517          	auipc	a0,0x5
    80001bc6:	5ce50513          	addi	a0,a0,1486 # 80007190 <etext+0x190>
    80001bca:	6d7010ef          	jal	80003aa0 <namei>
    80001bce:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001bd2:	478d                	li	a5,3
    80001bd4:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001bd6:	8526                	mv	a0,s1
    80001bd8:	884ff0ef          	jal	80000c5c <release>
}
    80001bdc:	60e2                	ld	ra,24(sp)
    80001bde:	6442                	ld	s0,16(sp)
    80001be0:	64a2                	ld	s1,8(sp)
    80001be2:	6105                	addi	sp,sp,32
    80001be4:	8082                	ret

0000000080001be6 <growproc>:
{
    80001be6:	1101                	addi	sp,sp,-32
    80001be8:	ec06                	sd	ra,24(sp)
    80001bea:	e822                	sd	s0,16(sp)
    80001bec:	e426                	sd	s1,8(sp)
    80001bee:	e04a                	sd	s2,0(sp)
    80001bf0:	1000                	addi	s0,sp,32
    80001bf2:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001bf4:	cefff0ef          	jal	800018e2 <myproc>
    80001bf8:	892a                	mv	s2,a0
  sz = p->sz;
    80001bfa:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001bfc:	02905963          	blez	s1,80001c2e <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001c00:	00b48633          	add	a2,s1,a1
    80001c04:	020007b7          	lui	a5,0x2000
    80001c08:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001c0a:	07b6                	slli	a5,a5,0xd
    80001c0c:	02c7ea63          	bltu	a5,a2,80001c40 <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001c10:	4691                	li	a3,4
    80001c12:	6928                	ld	a0,80(a0)
    80001c14:	e68ff0ef          	jal	8000127c <uvmalloc>
    80001c18:	85aa                	mv	a1,a0
    80001c1a:	c50d                	beqz	a0,80001c44 <growproc+0x5e>
  p->sz = sz;
    80001c1c:	04b93423          	sd	a1,72(s2)
  return 0;
    80001c20:	4501                	li	a0,0
}
    80001c22:	60e2                	ld	ra,24(sp)
    80001c24:	6442                	ld	s0,16(sp)
    80001c26:	64a2                	ld	s1,8(sp)
    80001c28:	6902                	ld	s2,0(sp)
    80001c2a:	6105                	addi	sp,sp,32
    80001c2c:	8082                	ret
  } else if (n < 0) {
    80001c2e:	fe04d7e3          	bgez	s1,80001c1c <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001c32:	00b48633          	add	a2,s1,a1
    80001c36:	6928                	ld	a0,80(a0)
    80001c38:	e00ff0ef          	jal	80001238 <uvmdealloc>
    80001c3c:	85aa                	mv	a1,a0
    80001c3e:	bff9                	j	80001c1c <growproc+0x36>
      return -1;
    80001c40:	557d                	li	a0,-1
    80001c42:	b7c5                	j	80001c22 <growproc+0x3c>
      return -1;
    80001c44:	557d                	li	a0,-1
    80001c46:	bff1                	j	80001c22 <growproc+0x3c>

0000000080001c48 <kfork>:
{
    80001c48:	7139                	addi	sp,sp,-64
    80001c4a:	fc06                	sd	ra,56(sp)
    80001c4c:	f822                	sd	s0,48(sp)
    80001c4e:	f04a                	sd	s2,32(sp)
    80001c50:	e456                	sd	s5,8(sp)
    80001c52:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001c54:	c8fff0ef          	jal	800018e2 <myproc>
    80001c58:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001c5a:	ea1ff0ef          	jal	80001afa <allocproc>
    80001c5e:	0e050a63          	beqz	a0,80001d52 <kfork+0x10a>
    80001c62:	e852                	sd	s4,16(sp)
    80001c64:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001c66:	048ab603          	ld	a2,72(s5)
    80001c6a:	692c                	ld	a1,80(a0)
    80001c6c:	050ab503          	ld	a0,80(s5)
    80001c70:	f44ff0ef          	jal	800013b4 <uvmcopy>
    80001c74:	04054a63          	bltz	a0,80001cc8 <kfork+0x80>
    80001c78:	f426                	sd	s1,40(sp)
    80001c7a:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001c7c:	048ab783          	ld	a5,72(s5)
    80001c80:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001c84:	058ab683          	ld	a3,88(s5)
    80001c88:	87b6                	mv	a5,a3
    80001c8a:	058a3703          	ld	a4,88(s4)
    80001c8e:	12068693          	addi	a3,a3,288
    80001c92:	0007b803          	ld	a6,0(a5)
    80001c96:	6788                	ld	a0,8(a5)
    80001c98:	6b8c                	ld	a1,16(a5)
    80001c9a:	6f90                	ld	a2,24(a5)
    80001c9c:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001ca0:	e708                	sd	a0,8(a4)
    80001ca2:	eb0c                	sd	a1,16(a4)
    80001ca4:	ef10                	sd	a2,24(a4)
    80001ca6:	02078793          	addi	a5,a5,32
    80001caa:	02070713          	addi	a4,a4,32
    80001cae:	fed792e3          	bne	a5,a3,80001c92 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001cb2:	058a3783          	ld	a5,88(s4)
    80001cb6:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001cba:	0d0a8493          	addi	s1,s5,208
    80001cbe:	0d0a0913          	addi	s2,s4,208
    80001cc2:	150a8993          	addi	s3,s5,336
    80001cc6:	a831                	j	80001ce2 <kfork+0x9a>
    freeproc(np);
    80001cc8:	8552                	mv	a0,s4
    80001cca:	de5ff0ef          	jal	80001aae <freeproc>
    release(&np->lock);
    80001cce:	8552                	mv	a0,s4
    80001cd0:	f8dfe0ef          	jal	80000c5c <release>
    return -1;
    80001cd4:	597d                	li	s2,-1
    80001cd6:	6a42                	ld	s4,16(sp)
    80001cd8:	a0b5                	j	80001d44 <kfork+0xfc>
  for (i = 0; i < NOFILE; i++)
    80001cda:	04a1                	addi	s1,s1,8
    80001cdc:	0921                	addi	s2,s2,8
    80001cde:	01348963          	beq	s1,s3,80001cf0 <kfork+0xa8>
    if (p->ofile[i])
    80001ce2:	6088                	ld	a0,0(s1)
    80001ce4:	d97d                	beqz	a0,80001cda <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ce6:	3f4020ef          	jal	800040da <filedup>
    80001cea:	00a93023          	sd	a0,0(s2)
    80001cee:	b7f5                	j	80001cda <kfork+0x92>
  np->cwd = idup(p->cwd);
    80001cf0:	150ab503          	ld	a0,336(s5)
    80001cf4:	500010ef          	jal	800031f4 <idup>
    80001cf8:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001cfc:	4641                	li	a2,16
    80001cfe:	158a8593          	addi	a1,s5,344
    80001d02:	158a0513          	addi	a0,s4,344
    80001d06:	8ccff0ef          	jal	80000dd2 <safestrcpy>
  pid = np->pid;
    80001d0a:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001d0e:	8552                	mv	a0,s4
    80001d10:	f4dfe0ef          	jal	80000c5c <release>
  acquire(&wait_lock);
    80001d14:	00010497          	auipc	s1,0x10
    80001d18:	60c48493          	addi	s1,s1,1548 # 80012320 <wait_lock>
    80001d1c:	8526                	mv	a0,s1
    80001d1e:	eb3fe0ef          	jal	80000bd0 <acquire>
  np->parent = p;
    80001d22:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001d26:	8526                	mv	a0,s1
    80001d28:	f35fe0ef          	jal	80000c5c <release>
  acquire(&np->lock);
    80001d2c:	8552                	mv	a0,s4
    80001d2e:	ea3fe0ef          	jal	80000bd0 <acquire>
  np->state = RUNNABLE;
    80001d32:	478d                	li	a5,3
    80001d34:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001d38:	8552                	mv	a0,s4
    80001d3a:	f23fe0ef          	jal	80000c5c <release>
  return pid;
    80001d3e:	74a2                	ld	s1,40(sp)
    80001d40:	69e2                	ld	s3,24(sp)
    80001d42:	6a42                	ld	s4,16(sp)
}
    80001d44:	854a                	mv	a0,s2
    80001d46:	70e2                	ld	ra,56(sp)
    80001d48:	7442                	ld	s0,48(sp)
    80001d4a:	7902                	ld	s2,32(sp)
    80001d4c:	6aa2                	ld	s5,8(sp)
    80001d4e:	6121                	addi	sp,sp,64
    80001d50:	8082                	ret
    return -1;
    80001d52:	597d                	li	s2,-1
    80001d54:	bfc5                	j	80001d44 <kfork+0xfc>

0000000080001d56 <scheduler>:
{ 
    80001d56:	715d                	addi	sp,sp,-80
    80001d58:	e486                	sd	ra,72(sp)
    80001d5a:	e0a2                	sd	s0,64(sp)
    80001d5c:	fc26                	sd	s1,56(sp)
    80001d5e:	f84a                	sd	s2,48(sp)
    80001d60:	f44e                	sd	s3,40(sp)
    80001d62:	f052                	sd	s4,32(sp)
    80001d64:	ec56                	sd	s5,24(sp)
    80001d66:	e85a                	sd	s6,16(sp)
    80001d68:	e45e                	sd	s7,8(sp)
    80001d6a:	e062                	sd	s8,0(sp)
    80001d6c:	0880                	addi	s0,sp,80
    80001d6e:	8792                	mv	a5,tp
  int id = r_tp();
    80001d70:	2781                	sext.w	a5,a5
  c->proc = 0; 
    80001d72:	00779b93          	slli	s7,a5,0x7
    80001d76:	00010717          	auipc	a4,0x10
    80001d7a:	59270713          	addi	a4,a4,1426 # 80012308 <pid_lock>
    80001d7e:	975e                	add	a4,a4,s7
    80001d80:	02073823          	sd	zero,48(a4)
      swtch(&c->context, &earliest_p->context); 
    80001d84:	00010717          	auipc	a4,0x10
    80001d88:	5bc70713          	addi	a4,a4,1468 # 80012340 <cpus+0x8>
    80001d8c:	9bba                	add	s7,s7,a4
    struct proc *earliest_p = 0; 
    80001d8e:	4b01                	li	s6,0
      if(p->state == RUNNABLE) { 
    80001d90:	498d                	li	s3,3
    for(p = proc; p < &proc[NPROC]; p++) { 
    80001d92:	00016a17          	auipc	s4,0x16
    80001d96:	3a6a0a13          	addi	s4,s4,934 # 80018138 <tickslock>
      earliest_p->state = RUNNING; 
    80001d9a:	4c11                	li	s8,4
      c->proc = earliest_p; 
    80001d9c:	079e                	slli	a5,a5,0x7
    80001d9e:	00010a97          	auipc	s5,0x10
    80001da2:	56aa8a93          	addi	s5,s5,1386 # 80012308 <pid_lock>
    80001da6:	9abe                	add	s5,s5,a5
    80001da8:	a8b9                	j	80001e06 <scheduler+0xb0>
      release(&p->lock); 
    80001daa:	8526                	mv	a0,s1
    80001dac:	eb1fe0ef          	jal	80000c5c <release>
    for(p = proc; p < &proc[NPROC]; p++) { 
    80001db0:	16848493          	addi	s1,s1,360
    80001db4:	03448963          	beq	s1,s4,80001de6 <scheduler+0x90>
      acquire(&p->lock); 
    80001db8:	8526                	mv	a0,s1
    80001dba:	e17fe0ef          	jal	80000bd0 <acquire>
      if(p->state == RUNNABLE) { 
    80001dbe:	4c9c                	lw	a5,24(s1)
    80001dc0:	ff3795e3          	bne	a5,s3,80001daa <scheduler+0x54>
        if(earliest_p == 0 || p->ctime < earliest_p->ctime) { 
    80001dc4:	00090a63          	beqz	s2,80001dd8 <scheduler+0x82>
    80001dc8:	58d8                	lw	a4,52(s1)
    80001dca:	03492783          	lw	a5,52(s2)
    80001dce:	fcf77ee3          	bgeu	a4,a5,80001daa <scheduler+0x54>
            release(&earliest_p->lock); 
    80001dd2:	854a                	mv	a0,s2
    80001dd4:	e89fe0ef          	jal	80000c5c <release>
    for(p = proc; p < &proc[NPROC]; p++) { 
    80001dd8:	16848793          	addi	a5,s1,360
    80001ddc:	03478d63          	beq	a5,s4,80001e16 <scheduler+0xc0>
    80001de0:	8926                	mv	s2,s1
    80001de2:	84be                	mv	s1,a5
    80001de4:	bfd1                	j	80001db8 <scheduler+0x62>
    if(earliest_p != 0) { 
    80001de6:	02090063          	beqz	s2,80001e06 <scheduler+0xb0>
      earliest_p->state = RUNNING; 
    80001dea:	01892c23          	sw	s8,24(s2)
      c->proc = earliest_p; 
    80001dee:	032ab823          	sd	s2,48(s5)
      swtch(&c->context, &earliest_p->context); 
    80001df2:	06090593          	addi	a1,s2,96
    80001df6:	855e                	mv	a0,s7
    80001df8:	5d8000ef          	jal	800023d0 <swtch>
      c->proc = 0; 
    80001dfc:	020ab823          	sd	zero,48(s5)
      release(&earliest_p->lock); 
    80001e00:	854a                	mv	a0,s2
    80001e02:	e5bfe0ef          	jal	80000c5c <release>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001e06:	10016073          	csrsi	sstatus,2
    struct proc *earliest_p = 0; 
    80001e0a:	895a                	mv	s2,s6
    for(p = proc; p < &proc[NPROC]; p++) { 
    80001e0c:	00011497          	auipc	s1,0x11
    80001e10:	92c48493          	addi	s1,s1,-1748 # 80012738 <proc>
    80001e14:	b755                	j	80001db8 <scheduler+0x62>
    80001e16:	8926                	mv	s2,s1
    80001e18:	bfc9                	j	80001dea <scheduler+0x94>

0000000080001e1a <sched>:
{
    80001e1a:	7179                	addi	sp,sp,-48
    80001e1c:	f406                	sd	ra,40(sp)
    80001e1e:	f022                	sd	s0,32(sp)
    80001e20:	ec26                	sd	s1,24(sp)
    80001e22:	e84a                	sd	s2,16(sp)
    80001e24:	e44e                	sd	s3,8(sp)
    80001e26:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e28:	abbff0ef          	jal	800018e2 <myproc>
    80001e2c:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001e2e:	d43fe0ef          	jal	80000b70 <holding>
    80001e32:	c92d                	beqz	a0,80001ea4 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r"(x));
    80001e34:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001e36:	2781                	sext.w	a5,a5
    80001e38:	079e                	slli	a5,a5,0x7
    80001e3a:	00010717          	auipc	a4,0x10
    80001e3e:	4ce70713          	addi	a4,a4,1230 # 80012308 <pid_lock>
    80001e42:	97ba                	add	a5,a5,a4
    80001e44:	0a87a703          	lw	a4,168(a5)
    80001e48:	4785                	li	a5,1
    80001e4a:	06f71363          	bne	a4,a5,80001eb0 <sched+0x96>
  if (p->state == RUNNING)
    80001e4e:	4c98                	lw	a4,24(s1)
    80001e50:	4791                	li	a5,4
    80001e52:	06f70563          	beq	a4,a5,80001ebc <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001e56:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001e5a:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001e5c:	e7b5                	bnez	a5,80001ec8 <sched+0xae>
  asm volatile("mv %0, tp" : "=r"(x));
    80001e5e:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001e60:	00010917          	auipc	s2,0x10
    80001e64:	4a890913          	addi	s2,s2,1192 # 80012308 <pid_lock>
    80001e68:	2781                	sext.w	a5,a5
    80001e6a:	079e                	slli	a5,a5,0x7
    80001e6c:	97ca                	add	a5,a5,s2
    80001e6e:	0ac7a983          	lw	s3,172(a5)
    80001e72:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001e74:	2781                	sext.w	a5,a5
    80001e76:	079e                	slli	a5,a5,0x7
    80001e78:	00010597          	auipc	a1,0x10
    80001e7c:	4c858593          	addi	a1,a1,1224 # 80012340 <cpus+0x8>
    80001e80:	95be                	add	a1,a1,a5
    80001e82:	06048513          	addi	a0,s1,96
    80001e86:	54a000ef          	jal	800023d0 <swtch>
    80001e8a:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001e8c:	2781                	sext.w	a5,a5
    80001e8e:	079e                	slli	a5,a5,0x7
    80001e90:	993e                	add	s2,s2,a5
    80001e92:	0b392623          	sw	s3,172(s2)
}
    80001e96:	70a2                	ld	ra,40(sp)
    80001e98:	7402                	ld	s0,32(sp)
    80001e9a:	64e2                	ld	s1,24(sp)
    80001e9c:	6942                	ld	s2,16(sp)
    80001e9e:	69a2                	ld	s3,8(sp)
    80001ea0:	6145                	addi	sp,sp,48
    80001ea2:	8082                	ret
    panic("sched p->lock");
    80001ea4:	00005517          	auipc	a0,0x5
    80001ea8:	2f450513          	addi	a0,a0,756 # 80007198 <etext+0x198>
    80001eac:	945fe0ef          	jal	800007f0 <panic>
    panic("sched locks");
    80001eb0:	00005517          	auipc	a0,0x5
    80001eb4:	2f850513          	addi	a0,a0,760 # 800071a8 <etext+0x1a8>
    80001eb8:	939fe0ef          	jal	800007f0 <panic>
    panic("sched RUNNING");
    80001ebc:	00005517          	auipc	a0,0x5
    80001ec0:	2fc50513          	addi	a0,a0,764 # 800071b8 <etext+0x1b8>
    80001ec4:	92dfe0ef          	jal	800007f0 <panic>
    panic("sched interruptible");
    80001ec8:	00005517          	auipc	a0,0x5
    80001ecc:	30050513          	addi	a0,a0,768 # 800071c8 <etext+0x1c8>
    80001ed0:	921fe0ef          	jal	800007f0 <panic>

0000000080001ed4 <yield>:
{
    80001ed4:	1101                	addi	sp,sp,-32
    80001ed6:	ec06                	sd	ra,24(sp)
    80001ed8:	e822                	sd	s0,16(sp)
    80001eda:	e426                	sd	s1,8(sp)
    80001edc:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001ede:	a05ff0ef          	jal	800018e2 <myproc>
    80001ee2:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001ee4:	cedfe0ef          	jal	80000bd0 <acquire>
  p->state = RUNNABLE;
    80001ee8:	478d                	li	a5,3
    80001eea:	cc9c                	sw	a5,24(s1)
  sched();
    80001eec:	f2fff0ef          	jal	80001e1a <sched>
  release(&p->lock);
    80001ef0:	8526                	mv	a0,s1
    80001ef2:	d6bfe0ef          	jal	80000c5c <release>
}
    80001ef6:	60e2                	ld	ra,24(sp)
    80001ef8:	6442                	ld	s0,16(sp)
    80001efa:	64a2                	ld	s1,8(sp)
    80001efc:	6105                	addi	sp,sp,32
    80001efe:	8082                	ret

0000000080001f00 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001f00:	1101                	addi	sp,sp,-32
    80001f02:	ec06                	sd	ra,24(sp)
    80001f04:	e822                	sd	s0,16(sp)
    80001f06:	e426                	sd	s1,8(sp)
    80001f08:	e04a                	sd	s2,0(sp)
    80001f0a:	1000                	addi	s0,sp,32
    80001f0c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001f0e:	9d5ff0ef          	jal	800018e2 <myproc>
    80001f12:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001f14:	cbdfe0ef          	jal	80000bd0 <acquire>
  if (chan == 0)
    80001f18:	cc81                	beqz	s1,80001f30 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001f1a:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001f1e:	854a                	mv	a0,s2
    80001f20:	d3dfe0ef          	jal	80000c5c <release>
}
    80001f24:	60e2                	ld	ra,24(sp)
    80001f26:	6442                	ld	s0,16(sp)
    80001f28:	64a2                	ld	s1,8(sp)
    80001f2a:	6902                	ld	s2,0(sp)
    80001f2c:	6105                	addi	sp,sp,32
    80001f2e:	8082                	ret
    panic("sleep_prepare: zero chan");
    80001f30:	00005517          	auipc	a0,0x5
    80001f34:	2b050513          	addi	a0,a0,688 # 800071e0 <etext+0x1e0>
    80001f38:	8b9fe0ef          	jal	800007f0 <panic>

0000000080001f3c <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80001f3c:	1101                	addi	sp,sp,-32
    80001f3e:	ec06                	sd	ra,24(sp)
    80001f40:	e822                	sd	s0,16(sp)
    80001f42:	e426                	sd	s1,8(sp)
    80001f44:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f46:	99dff0ef          	jal	800018e2 <myproc>
    80001f4a:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80001f4c:	c85fe0ef          	jal	80000bd0 <acquire>
  if (p->chan != 0) {
    80001f50:	709c                	ld	a5,32(s1)
    80001f52:	c789                	beqz	a5,80001f5c <sleep+0x20>
    p->state = SLEEPING;
    80001f54:	4789                	li	a5,2
    80001f56:	cc9c                	sw	a5,24(s1)
    sched();
    80001f58:	ec3ff0ef          	jal	80001e1a <sched>
  }
  release(&p->lock);
    80001f5c:	8526                	mv	a0,s1
    80001f5e:	cfffe0ef          	jal	80000c5c <release>
}
    80001f62:	60e2                	ld	ra,24(sp)
    80001f64:	6442                	ld	s0,16(sp)
    80001f66:	64a2                	ld	s1,8(sp)
    80001f68:	6105                	addi	sp,sp,32
    80001f6a:	8082                	ret

0000000080001f6c <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80001f6c:	7139                	addi	sp,sp,-64
    80001f6e:	fc06                	sd	ra,56(sp)
    80001f70:	f822                	sd	s0,48(sp)
    80001f72:	f426                	sd	s1,40(sp)
    80001f74:	f04a                	sd	s2,32(sp)
    80001f76:	ec4e                	sd	s3,24(sp)
    80001f78:	e852                	sd	s4,16(sp)
    80001f7a:	e456                	sd	s5,8(sp)
    80001f7c:	0080                	addi	s0,sp,64
    80001f7e:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001f80:	00010497          	auipc	s1,0x10
    80001f84:	7b848493          	addi	s1,s1,1976 # 80012738 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80001f88:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80001f8a:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80001f8c:	00016997          	auipc	s3,0x16
    80001f90:	1ac98993          	addi	s3,s3,428 # 80018138 <tickslock>
    80001f94:	a801                	j	80001fa4 <wakeup+0x38>
      }
    }
    release(&p->lock);
    80001f96:	8526                	mv	a0,s1
    80001f98:	cc5fe0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001f9c:	16848493          	addi	s1,s1,360
    80001fa0:	03348063          	beq	s1,s3,80001fc0 <wakeup+0x54>
    acquire(&p->lock);
    80001fa4:	8526                	mv	a0,s1
    80001fa6:	c2bfe0ef          	jal	80000bd0 <acquire>
    if (p->chan == chan) {
    80001faa:	709c                	ld	a5,32(s1)
    80001fac:	ff2795e3          	bne	a5,s2,80001f96 <wakeup+0x2a>
      p->chan = 0;
    80001fb0:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80001fb4:	4c9c                	lw	a5,24(s1)
    80001fb6:	ff4790e3          	bne	a5,s4,80001f96 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001fba:	0154ac23          	sw	s5,24(s1)
    80001fbe:	bfe1                	j	80001f96 <wakeup+0x2a>
  }
}
    80001fc0:	70e2                	ld	ra,56(sp)
    80001fc2:	7442                	ld	s0,48(sp)
    80001fc4:	74a2                	ld	s1,40(sp)
    80001fc6:	7902                	ld	s2,32(sp)
    80001fc8:	69e2                	ld	s3,24(sp)
    80001fca:	6a42                	ld	s4,16(sp)
    80001fcc:	6aa2                	ld	s5,8(sp)
    80001fce:	6121                	addi	sp,sp,64
    80001fd0:	8082                	ret

0000000080001fd2 <reparent>:
{
    80001fd2:	7179                	addi	sp,sp,-48
    80001fd4:	f406                	sd	ra,40(sp)
    80001fd6:	f022                	sd	s0,32(sp)
    80001fd8:	ec26                	sd	s1,24(sp)
    80001fda:	e84a                	sd	s2,16(sp)
    80001fdc:	e44e                	sd	s3,8(sp)
    80001fde:	e052                	sd	s4,0(sp)
    80001fe0:	1800                	addi	s0,sp,48
    80001fe2:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001fe4:	00010497          	auipc	s1,0x10
    80001fe8:	75448493          	addi	s1,s1,1876 # 80012738 <proc>
      pp->parent = initproc;
    80001fec:	00008a17          	auipc	s4,0x8
    80001ff0:	214a0a13          	addi	s4,s4,532 # 8000a200 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001ff4:	00016997          	auipc	s3,0x16
    80001ff8:	14498993          	addi	s3,s3,324 # 80018138 <tickslock>
    80001ffc:	a029                	j	80002006 <reparent+0x34>
    80001ffe:	16848493          	addi	s1,s1,360
    80002002:	01348b63          	beq	s1,s3,80002018 <reparent+0x46>
    if (pp->parent == p) {
    80002006:	7c9c                	ld	a5,56(s1)
    80002008:	ff279be3          	bne	a5,s2,80001ffe <reparent+0x2c>
      pp->parent = initproc;
    8000200c:	000a3503          	ld	a0,0(s4)
    80002010:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002012:	f5bff0ef          	jal	80001f6c <wakeup>
    80002016:	b7e5                	j	80001ffe <reparent+0x2c>
}
    80002018:	70a2                	ld	ra,40(sp)
    8000201a:	7402                	ld	s0,32(sp)
    8000201c:	64e2                	ld	s1,24(sp)
    8000201e:	6942                	ld	s2,16(sp)
    80002020:	69a2                	ld	s3,8(sp)
    80002022:	6a02                	ld	s4,0(sp)
    80002024:	6145                	addi	sp,sp,48
    80002026:	8082                	ret

0000000080002028 <kexit>:
{
    80002028:	7179                	addi	sp,sp,-48
    8000202a:	f406                	sd	ra,40(sp)
    8000202c:	f022                	sd	s0,32(sp)
    8000202e:	ec26                	sd	s1,24(sp)
    80002030:	e84a                	sd	s2,16(sp)
    80002032:	e44e                	sd	s3,8(sp)
    80002034:	e052                	sd	s4,0(sp)
    80002036:	1800                	addi	s0,sp,48
    80002038:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000203a:	8a9ff0ef          	jal	800018e2 <myproc>
    8000203e:	89aa                	mv	s3,a0
  if (p == initproc)
    80002040:	00008797          	auipc	a5,0x8
    80002044:	1c07b783          	ld	a5,448(a5) # 8000a200 <initproc>
    80002048:	0d050493          	addi	s1,a0,208
    8000204c:	15050913          	addi	s2,a0,336
    80002050:	00a79f63          	bne	a5,a0,8000206e <kexit+0x46>
    panic("init exiting");
    80002054:	00005517          	auipc	a0,0x5
    80002058:	1ac50513          	addi	a0,a0,428 # 80007200 <etext+0x200>
    8000205c:	f94fe0ef          	jal	800007f0 <panic>
      fileclose(f);
    80002060:	0c0020ef          	jal	80004120 <fileclose>
      p->ofile[fd] = 0;
    80002064:	0004b023          	sd	zero,0(s1)
  for (int fd = 0; fd < NOFILE; fd++) {
    80002068:	04a1                	addi	s1,s1,8
    8000206a:	01248563          	beq	s1,s2,80002074 <kexit+0x4c>
    if (p->ofile[fd]) {
    8000206e:	6088                	ld	a0,0(s1)
    80002070:	f965                	bnez	a0,80002060 <kexit+0x38>
    80002072:	bfdd                	j	80002068 <kexit+0x40>
  begin_op();
    80002074:	401010ef          	jal	80003c74 <begin_op>
  iput(p->cwd);
    80002078:	1509b503          	ld	a0,336(s3)
    8000207c:	330010ef          	jal	800033ac <iput>
  end_op();
    80002080:	47b010ef          	jal	80003cfa <end_op>
  p->cwd = 0;
    80002084:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002088:	00010497          	auipc	s1,0x10
    8000208c:	29848493          	addi	s1,s1,664 # 80012320 <wait_lock>
    80002090:	8526                	mv	a0,s1
    80002092:	b3ffe0ef          	jal	80000bd0 <acquire>
  reparent(p);
    80002096:	854e                	mv	a0,s3
    80002098:	f3bff0ef          	jal	80001fd2 <reparent>
  wakeup(p->parent);
    8000209c:	0389b503          	ld	a0,56(s3)
    800020a0:	ecdff0ef          	jal	80001f6c <wakeup>
  acquire(&p->lock);
    800020a4:	854e                	mv	a0,s3
    800020a6:	b2bfe0ef          	jal	80000bd0 <acquire>
  p->xstate = status;
    800020aa:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800020ae:	4795                	li	a5,5
    800020b0:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800020b4:	8526                	mv	a0,s1
    800020b6:	ba7fe0ef          	jal	80000c5c <release>
  sched();
    800020ba:	d61ff0ef          	jal	80001e1a <sched>
  panic("zombie exit");
    800020be:	00005517          	auipc	a0,0x5
    800020c2:	15250513          	addi	a0,a0,338 # 80007210 <etext+0x210>
    800020c6:	f2afe0ef          	jal	800007f0 <panic>

00000000800020ca <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800020ca:	c525                	beqz	a0,80002132 <kkill+0x68>
{
    800020cc:	7179                	addi	sp,sp,-48
    800020ce:	f406                	sd	ra,40(sp)
    800020d0:	f022                	sd	s0,32(sp)
    800020d2:	ec26                	sd	s1,24(sp)
    800020d4:	e84a                	sd	s2,16(sp)
    800020d6:	e44e                	sd	s3,8(sp)
    800020d8:	1800                	addi	s0,sp,48
    800020da:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800020dc:	00010497          	auipc	s1,0x10
    800020e0:	65c48493          	addi	s1,s1,1628 # 80012738 <proc>
    800020e4:	00016997          	auipc	s3,0x16
    800020e8:	05498993          	addi	s3,s3,84 # 80018138 <tickslock>
    acquire(&p->lock);
    800020ec:	8526                	mv	a0,s1
    800020ee:	ae3fe0ef          	jal	80000bd0 <acquire>
    if (p->pid == pid) {
    800020f2:	589c                	lw	a5,48(s1)
    800020f4:	01278b63          	beq	a5,s2,8000210a <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800020f8:	8526                	mv	a0,s1
    800020fa:	b63fe0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800020fe:	16848493          	addi	s1,s1,360
    80002102:	ff3495e3          	bne	s1,s3,800020ec <kkill+0x22>
  }
  return -1;
    80002106:	557d                	li	a0,-1
    80002108:	a819                	j	8000211e <kkill+0x54>
      p->killed = 1;
    8000210a:	4785                	li	a5,1
    8000210c:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    8000210e:	4c98                	lw	a4,24(s1)
    80002110:	4789                	li	a5,2
    80002112:	00f70d63          	beq	a4,a5,8000212c <kkill+0x62>
      release(&p->lock);
    80002116:	8526                	mv	a0,s1
    80002118:	b45fe0ef          	jal	80000c5c <release>
      return 0;
    8000211c:	4501                	li	a0,0
}
    8000211e:	70a2                	ld	ra,40(sp)
    80002120:	7402                	ld	s0,32(sp)
    80002122:	64e2                	ld	s1,24(sp)
    80002124:	6942                	ld	s2,16(sp)
    80002126:	69a2                	ld	s3,8(sp)
    80002128:	6145                	addi	sp,sp,48
    8000212a:	8082                	ret
        p->state = RUNNABLE;
    8000212c:	478d                	li	a5,3
    8000212e:	cc9c                	sw	a5,24(s1)
    80002130:	b7dd                	j	80002116 <kkill+0x4c>
    return -1;
    80002132:	557d                	li	a0,-1
}
    80002134:	8082                	ret

0000000080002136 <setkilled>:

void
setkilled(struct proc *p)
{
    80002136:	1101                	addi	sp,sp,-32
    80002138:	ec06                	sd	ra,24(sp)
    8000213a:	e822                	sd	s0,16(sp)
    8000213c:	e426                	sd	s1,8(sp)
    8000213e:	1000                	addi	s0,sp,32
    80002140:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002142:	a8ffe0ef          	jal	80000bd0 <acquire>
  p->killed = 1;
    80002146:	4785                	li	a5,1
    80002148:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    8000214a:	8526                	mv	a0,s1
    8000214c:	b11fe0ef          	jal	80000c5c <release>
}
    80002150:	60e2                	ld	ra,24(sp)
    80002152:	6442                	ld	s0,16(sp)
    80002154:	64a2                	ld	s1,8(sp)
    80002156:	6105                	addi	sp,sp,32
    80002158:	8082                	ret

000000008000215a <killed>:

int
killed(struct proc *p)
{
    8000215a:	1101                	addi	sp,sp,-32
    8000215c:	ec06                	sd	ra,24(sp)
    8000215e:	e822                	sd	s0,16(sp)
    80002160:	e426                	sd	s1,8(sp)
    80002162:	e04a                	sd	s2,0(sp)
    80002164:	1000                	addi	s0,sp,32
    80002166:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002168:	a69fe0ef          	jal	80000bd0 <acquire>
  k = p->killed;
    8000216c:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    80002170:	8526                	mv	a0,s1
    80002172:	aebfe0ef          	jal	80000c5c <release>
  return k;
}
    80002176:	854a                	mv	a0,s2
    80002178:	60e2                	ld	ra,24(sp)
    8000217a:	6442                	ld	s0,16(sp)
    8000217c:	64a2                	ld	s1,8(sp)
    8000217e:	6902                	ld	s2,0(sp)
    80002180:	6105                	addi	sp,sp,32
    80002182:	8082                	ret

0000000080002184 <kwait>:
{
    80002184:	715d                	addi	sp,sp,-80
    80002186:	e486                	sd	ra,72(sp)
    80002188:	e0a2                	sd	s0,64(sp)
    8000218a:	fc26                	sd	s1,56(sp)
    8000218c:	f84a                	sd	s2,48(sp)
    8000218e:	f44e                	sd	s3,40(sp)
    80002190:	f052                	sd	s4,32(sp)
    80002192:	ec56                	sd	s5,24(sp)
    80002194:	e85a                	sd	s6,16(sp)
    80002196:	e45e                	sd	s7,8(sp)
    80002198:	e062                	sd	s8,0(sp)
    8000219a:	0880                	addi	s0,sp,80
    8000219c:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    8000219e:	f44ff0ef          	jal	800018e2 <myproc>
    800021a2:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800021a4:	00010517          	auipc	a0,0x10
    800021a8:	17c50513          	addi	a0,a0,380 # 80012320 <wait_lock>
    800021ac:	a25fe0ef          	jal	80000bd0 <acquire>
    havekids = 0;
    800021b0:	4c01                	li	s8,0
        if (pp->state == ZOMBIE) {
    800021b2:	4a15                	li	s4,5
        havekids = 1;
    800021b4:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800021b6:	00016997          	auipc	s3,0x16
    800021ba:	f8298993          	addi	s3,s3,-126 # 80018138 <tickslock>
    release(&wait_lock);
    800021be:	00010b97          	auipc	s7,0x10
    800021c2:	162b8b93          	addi	s7,s7,354 # 80012320 <wait_lock>
    800021c6:	a84d                	j	80002278 <kwait+0xf4>
          pid = pp->pid;
    800021c8:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    800021cc:	000b0e63          	beqz	s6,800021e8 <kwait+0x64>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800021d0:	4711                	li	a4,4
    800021d2:	02c48693          	addi	a3,s1,44
    800021d6:	865a                	mv	a2,s6
    800021d8:	04893583          	ld	a1,72(s2)
    800021dc:	05093503          	ld	a0,80(s2)
    800021e0:	b38ff0ef          	jal	80001518 <copyout>
          if (addr != 0 &&
    800021e4:	02054d63          	bltz	a0,8000221e <kwait+0x9a>
          pp->parent = 0;
    800021e8:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800021ec:	8526                	mv	a0,s1
    800021ee:	8c1ff0ef          	jal	80001aae <freeproc>
          release(&pp->lock);
    800021f2:	8526                	mv	a0,s1
    800021f4:	a69fe0ef          	jal	80000c5c <release>
          release(&wait_lock);
    800021f8:	00010517          	auipc	a0,0x10
    800021fc:	12850513          	addi	a0,a0,296 # 80012320 <wait_lock>
    80002200:	a5dfe0ef          	jal	80000c5c <release>
}
    80002204:	854e                	mv	a0,s3
    80002206:	60a6                	ld	ra,72(sp)
    80002208:	6406                	ld	s0,64(sp)
    8000220a:	74e2                	ld	s1,56(sp)
    8000220c:	7942                	ld	s2,48(sp)
    8000220e:	79a2                	ld	s3,40(sp)
    80002210:	7a02                	ld	s4,32(sp)
    80002212:	6ae2                	ld	s5,24(sp)
    80002214:	6b42                	ld	s6,16(sp)
    80002216:	6ba2                	ld	s7,8(sp)
    80002218:	6c02                	ld	s8,0(sp)
    8000221a:	6161                	addi	sp,sp,80
    8000221c:	8082                	ret
            release(&pp->lock);
    8000221e:	8526                	mv	a0,s1
    80002220:	a3dfe0ef          	jal	80000c5c <release>
            release(&wait_lock);
    80002224:	00010517          	auipc	a0,0x10
    80002228:	0fc50513          	addi	a0,a0,252 # 80012320 <wait_lock>
    8000222c:	a31fe0ef          	jal	80000c5c <release>
            return -1;
    80002230:	59fd                	li	s3,-1
    80002232:	bfc9                	j	80002204 <kwait+0x80>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002234:	16848493          	addi	s1,s1,360
    80002238:	03348063          	beq	s1,s3,80002258 <kwait+0xd4>
      if (pp->parent == p) {
    8000223c:	7c9c                	ld	a5,56(s1)
    8000223e:	ff279be3          	bne	a5,s2,80002234 <kwait+0xb0>
        acquire(&pp->lock);
    80002242:	8526                	mv	a0,s1
    80002244:	98dfe0ef          	jal	80000bd0 <acquire>
        if (pp->state == ZOMBIE) {
    80002248:	4c9c                	lw	a5,24(s1)
    8000224a:	f7478fe3          	beq	a5,s4,800021c8 <kwait+0x44>
        release(&pp->lock);
    8000224e:	8526                	mv	a0,s1
    80002250:	a0dfe0ef          	jal	80000c5c <release>
        havekids = 1;
    80002254:	8756                	mv	a4,s5
    80002256:	bff9                	j	80002234 <kwait+0xb0>
    if (!havekids || killed(p)) {
    80002258:	c715                	beqz	a4,80002284 <kwait+0x100>
    8000225a:	854a                	mv	a0,s2
    8000225c:	effff0ef          	jal	8000215a <killed>
    80002260:	e115                	bnez	a0,80002284 <kwait+0x100>
    sleep_prepare(p); //DOC: wait-sleep
    80002262:	854a                	mv	a0,s2
    80002264:	c9dff0ef          	jal	80001f00 <sleep_prepare>
    release(&wait_lock);
    80002268:	855e                	mv	a0,s7
    8000226a:	9f3fe0ef          	jal	80000c5c <release>
    sleep();
    8000226e:	ccfff0ef          	jal	80001f3c <sleep>
    acquire(&wait_lock);
    80002272:	855e                	mv	a0,s7
    80002274:	95dfe0ef          	jal	80000bd0 <acquire>
    havekids = 0;
    80002278:	8762                	mv	a4,s8
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000227a:	00010497          	auipc	s1,0x10
    8000227e:	4be48493          	addi	s1,s1,1214 # 80012738 <proc>
    80002282:	bf6d                	j	8000223c <kwait+0xb8>
      release(&wait_lock);
    80002284:	00010517          	auipc	a0,0x10
    80002288:	09c50513          	addi	a0,a0,156 # 80012320 <wait_lock>
    8000228c:	9d1fe0ef          	jal	80000c5c <release>
      return -1;
    80002290:	59fd                	li	s3,-1
    80002292:	bf8d                	j	80002204 <kwait+0x80>

0000000080002294 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002294:	7179                	addi	sp,sp,-48
    80002296:	f406                	sd	ra,40(sp)
    80002298:	f022                	sd	s0,32(sp)
    8000229a:	ec26                	sd	s1,24(sp)
    8000229c:	e84a                	sd	s2,16(sp)
    8000229e:	e44e                	sd	s3,8(sp)
    800022a0:	e052                	sd	s4,0(sp)
    800022a2:	1800                	addi	s0,sp,48
    800022a4:	84aa                	mv	s1,a0
    800022a6:	892e                	mv	s2,a1
    800022a8:	89b2                	mv	s3,a2
    800022aa:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022ac:	e36ff0ef          	jal	800018e2 <myproc>
  if (user_dst) {
    800022b0:	c085                	beqz	s1,800022d0 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    800022b2:	8752                	mv	a4,s4
    800022b4:	86ce                	mv	a3,s3
    800022b6:	864a                	mv	a2,s2
    800022b8:	652c                	ld	a1,72(a0)
    800022ba:	6928                	ld	a0,80(a0)
    800022bc:	a5cff0ef          	jal	80001518 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800022c0:	70a2                	ld	ra,40(sp)
    800022c2:	7402                	ld	s0,32(sp)
    800022c4:	64e2                	ld	s1,24(sp)
    800022c6:	6942                	ld	s2,16(sp)
    800022c8:	69a2                	ld	s3,8(sp)
    800022ca:	6a02                	ld	s4,0(sp)
    800022cc:	6145                	addi	sp,sp,48
    800022ce:	8082                	ret
    memmove((char *)dst, src, len);
    800022d0:	000a061b          	sext.w	a2,s4
    800022d4:	85ce                	mv	a1,s3
    800022d6:	854a                	mv	a0,s2
    800022d8:	a19fe0ef          	jal	80000cf0 <memmove>
    return 0;
    800022dc:	8526                	mv	a0,s1
    800022de:	b7cd                	j	800022c0 <either_copyout+0x2c>

00000000800022e0 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800022e0:	7179                	addi	sp,sp,-48
    800022e2:	f406                	sd	ra,40(sp)
    800022e4:	f022                	sd	s0,32(sp)
    800022e6:	ec26                	sd	s1,24(sp)
    800022e8:	e84a                	sd	s2,16(sp)
    800022ea:	e44e                	sd	s3,8(sp)
    800022ec:	e052                	sd	s4,0(sp)
    800022ee:	1800                	addi	s0,sp,48
    800022f0:	892a                	mv	s2,a0
    800022f2:	84ae                	mv	s1,a1
    800022f4:	89b2                	mv	s3,a2
    800022f6:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022f8:	deaff0ef          	jal	800018e2 <myproc>
  if (user_src) {
    800022fc:	c085                	beqz	s1,8000231c <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800022fe:	8752                	mv	a4,s4
    80002300:	86ce                	mv	a3,s3
    80002302:	864a                	mv	a2,s2
    80002304:	652c                	ld	a1,72(a0)
    80002306:	6928                	ld	a0,80(a0)
    80002308:	afcff0ef          	jal	80001604 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    8000230c:	70a2                	ld	ra,40(sp)
    8000230e:	7402                	ld	s0,32(sp)
    80002310:	64e2                	ld	s1,24(sp)
    80002312:	6942                	ld	s2,16(sp)
    80002314:	69a2                	ld	s3,8(sp)
    80002316:	6a02                	ld	s4,0(sp)
    80002318:	6145                	addi	sp,sp,48
    8000231a:	8082                	ret
    memmove(dst, (char *)src, len);
    8000231c:	000a061b          	sext.w	a2,s4
    80002320:	85ce                	mv	a1,s3
    80002322:	854a                	mv	a0,s2
    80002324:	9cdfe0ef          	jal	80000cf0 <memmove>
    return 0;
    80002328:	8526                	mv	a0,s1
    8000232a:	b7cd                	j	8000230c <either_copyin+0x2c>

000000008000232c <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000232c:	715d                	addi	sp,sp,-80
    8000232e:	e486                	sd	ra,72(sp)
    80002330:	e0a2                	sd	s0,64(sp)
    80002332:	fc26                	sd	s1,56(sp)
    80002334:	f84a                	sd	s2,48(sp)
    80002336:	f44e                	sd	s3,40(sp)
    80002338:	f052                	sd	s4,32(sp)
    8000233a:	ec56                	sd	s5,24(sp)
    8000233c:	e85a                	sd	s6,16(sp)
    8000233e:	e45e                	sd	s7,8(sp)
    80002340:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002342:	00005517          	auipc	a0,0x5
    80002346:	d3650513          	addi	a0,a0,-714 # 80007078 <etext+0x78>
    8000234a:	9c0fe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000234e:	00010497          	auipc	s1,0x10
    80002352:	54248493          	addi	s1,s1,1346 # 80012890 <proc+0x158>
    80002356:	00016917          	auipc	s2,0x16
    8000235a:	f3a90913          	addi	s2,s2,-198 # 80018290 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000235e:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002360:	00005997          	auipc	s3,0x5
    80002364:	ec098993          	addi	s3,s3,-320 # 80007220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    80002368:	00005a97          	auipc	s5,0x5
    8000236c:	ec0a8a93          	addi	s5,s5,-320 # 80007228 <etext+0x228>
    printk("\n");
    80002370:	00005a17          	auipc	s4,0x5
    80002374:	d08a0a13          	addi	s4,s4,-760 # 80007078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002378:	00005b97          	auipc	s7,0x5
    8000237c:	3d0b8b93          	addi	s7,s7,976 # 80007748 <states.0>
    80002380:	a829                	j	8000239a <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002382:	ed86a583          	lw	a1,-296(a3)
    80002386:	8556                	mv	a0,s5
    80002388:	982fe0ef          	jal	8000050a <printk>
    printk("\n");
    8000238c:	8552                	mv	a0,s4
    8000238e:	97cfe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002392:	16848493          	addi	s1,s1,360
    80002396:	03248263          	beq	s1,s2,800023ba <procdump+0x8e>
    if (p->state == UNUSED)
    8000239a:	86a6                	mv	a3,s1
    8000239c:	ec04a783          	lw	a5,-320(s1)
    800023a0:	dbed                	beqz	a5,80002392 <procdump+0x66>
      state = "???";
    800023a2:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023a4:	fcfb6fe3          	bltu	s6,a5,80002382 <procdump+0x56>
    800023a8:	02079713          	slli	a4,a5,0x20
    800023ac:	01d75793          	srli	a5,a4,0x1d
    800023b0:	97de                	add	a5,a5,s7
    800023b2:	6390                	ld	a2,0(a5)
    800023b4:	f679                	bnez	a2,80002382 <procdump+0x56>
      state = "???";
    800023b6:	864e                	mv	a2,s3
    800023b8:	b7e9                	j	80002382 <procdump+0x56>
  }
}
    800023ba:	60a6                	ld	ra,72(sp)
    800023bc:	6406                	ld	s0,64(sp)
    800023be:	74e2                	ld	s1,56(sp)
    800023c0:	7942                	ld	s2,48(sp)
    800023c2:	79a2                	ld	s3,40(sp)
    800023c4:	7a02                	ld	s4,32(sp)
    800023c6:	6ae2                	ld	s5,24(sp)
    800023c8:	6b42                	ld	s6,16(sp)
    800023ca:	6ba2                	ld	s7,8(sp)
    800023cc:	6161                	addi	sp,sp,80
    800023ce:	8082                	ret

00000000800023d0 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800023d0:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800023d4:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800023d8:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800023da:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800023dc:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800023e0:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800023e4:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800023e8:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800023ec:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800023f0:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800023f4:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800023f8:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800023fc:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002400:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002404:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80002408:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    8000240c:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    8000240e:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002410:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002414:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80002418:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    8000241c:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002420:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002424:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002428:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    8000242c:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002430:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002434:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002438:	8082                	ret

000000008000243a <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000243a:	1141                	addi	sp,sp,-16
    8000243c:	e406                	sd	ra,8(sp)
    8000243e:	e022                	sd	s0,0(sp)
    80002440:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002442:	00005597          	auipc	a1,0x5
    80002446:	e2658593          	addi	a1,a1,-474 # 80007268 <etext+0x268>
    8000244a:	00016517          	auipc	a0,0x16
    8000244e:	cee50513          	addi	a0,a0,-786 # 80018138 <tickslock>
    80002452:	f08fe0ef          	jal	80000b5a <initlock>
}
    80002456:	60a2                	ld	ra,8(sp)
    80002458:	6402                	ld	s0,0(sp)
    8000245a:	0141                	addi	sp,sp,16
    8000245c:	8082                	ret

000000008000245e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000245e:	1141                	addi	sp,sp,-16
    80002460:	e422                	sd	s0,8(sp)
    80002462:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002464:	00003797          	auipc	a5,0x3
    80002468:	0fc78793          	addi	a5,a5,252 # 80005560 <kernelvec>
    8000246c:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002470:	6422                	ld	s0,8(sp)
    80002472:	0141                	addi	sp,sp,16
    80002474:	8082                	ret

0000000080002476 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002476:	1141                	addi	sp,sp,-16
    80002478:	e406                	sd	ra,8(sp)
    8000247a:	e022                	sd	s0,0(sp)
    8000247c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000247e:	c64ff0ef          	jal	800018e2 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002482:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002486:	04000737          	lui	a4,0x4000
    8000248a:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000248c:	0732                	slli	a4,a4,0xc
    8000248e:	00004797          	auipc	a5,0x4
    80002492:	b7278793          	addi	a5,a5,-1166 # 80006000 <_trampoline>
    80002496:	00004697          	auipc	a3,0x4
    8000249a:	b6a68693          	addi	a3,a3,-1174 # 80006000 <_trampoline>
    8000249e:	8f95                	sub	a5,a5,a3
    800024a0:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    800024a2:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800024a6:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    800024a8:	18002773          	csrr	a4,satp
    800024ac:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800024ae:	6d38                	ld	a4,88(a0)
    800024b0:	613c                	ld	a5,64(a0)
    800024b2:	6685                	lui	a3,0x1
    800024b4:	97b6                	add	a5,a5,a3
    800024b6:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800024b8:	6d3c                	ld	a5,88(a0)
    800024ba:	00000717          	auipc	a4,0x0
    800024be:	0f870713          	addi	a4,a4,248 # 800025b2 <usertrap>
    800024c2:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    800024c4:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    800024c6:	8712                	mv	a4,tp
    800024c8:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800024ca:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800024ce:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800024d2:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800024d6:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800024da:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    800024dc:	6f9c                	ld	a5,24(a5)
    800024de:	14179073          	csrw	sepc,a5
}
    800024e2:	60a2                	ld	ra,8(sp)
    800024e4:	6402                	ld	s0,0(sp)
    800024e6:	0141                	addi	sp,sp,16
    800024e8:	8082                	ret

00000000800024ea <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800024ea:	1101                	addi	sp,sp,-32
    800024ec:	ec06                	sd	ra,24(sp)
    800024ee:	e822                	sd	s0,16(sp)
    800024f0:	1000                	addi	s0,sp,32
  if (cpuid() == 0) {
    800024f2:	bc4ff0ef          	jal	800018b6 <cpuid>
    800024f6:	cd11                	beqz	a0,80002512 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800024f8:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800024fc:	000f4737          	lui	a4,0xf4
    80002500:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002504:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    80002506:	14d79073          	csrw	stimecmp,a5
}
    8000250a:	60e2                	ld	ra,24(sp)
    8000250c:	6442                	ld	s0,16(sp)
    8000250e:	6105                	addi	sp,sp,32
    80002510:	8082                	ret
    80002512:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80002514:	00016497          	auipc	s1,0x16
    80002518:	c2448493          	addi	s1,s1,-988 # 80018138 <tickslock>
    8000251c:	8526                	mv	a0,s1
    8000251e:	eb2fe0ef          	jal	80000bd0 <acquire>
    ticks++;
    80002522:	00008517          	auipc	a0,0x8
    80002526:	ce650513          	addi	a0,a0,-794 # 8000a208 <ticks>
    8000252a:	411c                	lw	a5,0(a0)
    8000252c:	2785                	addiw	a5,a5,1
    8000252e:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002530:	a3dff0ef          	jal	80001f6c <wakeup>
    release(&tickslock);
    80002534:	8526                	mv	a0,s1
    80002536:	f26fe0ef          	jal	80000c5c <release>
    8000253a:	64a2                	ld	s1,8(sp)
    8000253c:	bf75                	j	800024f8 <clockintr+0xe>

000000008000253e <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000253e:	1101                	addi	sp,sp,-32
    80002540:	ec06                	sd	ra,24(sp)
    80002542:	e822                	sd	s0,16(sp)
    80002544:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002546:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    8000254a:	57fd                	li	a5,-1
    8000254c:	17fe                	slli	a5,a5,0x3f
    8000254e:	07a5                	addi	a5,a5,9
    80002550:	00f70c63          	beq	a4,a5,80002568 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002554:	57fd                	li	a5,-1
    80002556:	17fe                	slli	a5,a5,0x3f
    80002558:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000255a:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000255c:	04f70763          	beq	a4,a5,800025aa <devintr+0x6c>
  }
}
    80002560:	60e2                	ld	ra,24(sp)
    80002562:	6442                	ld	s0,16(sp)
    80002564:	6105                	addi	sp,sp,32
    80002566:	8082                	ret
    80002568:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000256a:	0a4030ef          	jal	8000560e <plic_claim>
    8000256e:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002570:	47a9                	li	a5,10
    80002572:	00f50963          	beq	a0,a5,80002584 <devintr+0x46>
    } else if (irq == VIRTIO0_IRQ) {
    80002576:	4785                	li	a5,1
    80002578:	00f50963          	beq	a0,a5,8000258a <devintr+0x4c>
    return 1;
    8000257c:	4505                	li	a0,1
    } else if (irq) {
    8000257e:	e889                	bnez	s1,80002590 <devintr+0x52>
    80002580:	64a2                	ld	s1,8(sp)
    80002582:	bff9                	j	80002560 <devintr+0x22>
      uartintr();
    80002584:	c28fe0ef          	jal	800009ac <uartintr>
    if (irq)
    80002588:	a819                	j	8000259e <devintr+0x60>
      virtio_disk_intr();
    8000258a:	56e030ef          	jal	80005af8 <virtio_disk_intr>
    if (irq)
    8000258e:	a801                	j	8000259e <devintr+0x60>
      printk("unexpected interrupt irq=%d\n", irq);
    80002590:	85a6                	mv	a1,s1
    80002592:	00005517          	auipc	a0,0x5
    80002596:	cde50513          	addi	a0,a0,-802 # 80007270 <etext+0x270>
    8000259a:	f71fd0ef          	jal	8000050a <printk>
      plic_complete(irq);
    8000259e:	8526                	mv	a0,s1
    800025a0:	090030ef          	jal	80005630 <plic_complete>
    return 1;
    800025a4:	4505                	li	a0,1
    800025a6:	64a2                	ld	s1,8(sp)
    800025a8:	bf65                	j	80002560 <devintr+0x22>
    clockintr();
    800025aa:	f41ff0ef          	jal	800024ea <clockintr>
    return 2;
    800025ae:	4509                	li	a0,2
    800025b0:	bf45                	j	80002560 <devintr+0x22>

00000000800025b2 <usertrap>:
{
    800025b2:	1101                	addi	sp,sp,-32
    800025b4:	ec06                	sd	ra,24(sp)
    800025b6:	e822                	sd	s0,16(sp)
    800025b8:	e426                	sd	s1,8(sp)
    800025ba:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800025bc:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    800025c0:	1007f793          	andi	a5,a5,256
    800025c4:	e7bd                	bnez	a5,80002632 <usertrap+0x80>
  asm volatile("csrw stvec, %0" : : "r"(x));
    800025c6:	00003797          	auipc	a5,0x3
    800025ca:	f9a78793          	addi	a5,a5,-102 # 80005560 <kernelvec>
    800025ce:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800025d2:	b10ff0ef          	jal	800018e2 <myproc>
    800025d6:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800025d8:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    800025da:	14102773          	csrr	a4,sepc
    800025de:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    800025e0:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800025e4:	47a1                	li	a5,8
    800025e6:	04f70c63          	beq	a4,a5,8000263e <usertrap+0x8c>
  } else if ((which_dev = devintr()) != 0) {
    800025ea:	f55ff0ef          	jal	8000253e <devintr>
    800025ee:	e13d                	bnez	a0,80002654 <usertrap+0xa2>
    800025f0:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800025f4:	47bd                	li	a5,15
    800025f6:	08f70363          	beq	a4,a5,8000267c <usertrap+0xca>
    800025fa:	14202773          	csrr	a4,scause
    800025fe:	47b5                	li	a5,13
    80002600:	06f70e63          	beq	a4,a5,8000267c <usertrap+0xca>
    80002604:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002608:	5890                	lw	a2,48(s1)
    8000260a:	00005517          	auipc	a0,0x5
    8000260e:	ca650513          	addi	a0,a0,-858 # 800072b0 <etext+0x2b0>
    80002612:	ef9fd0ef          	jal	8000050a <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002616:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    8000261a:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000261e:	00005517          	auipc	a0,0x5
    80002622:	cc250513          	addi	a0,a0,-830 # 800072e0 <etext+0x2e0>
    80002626:	ee5fd0ef          	jal	8000050a <printk>
    setkilled(p);
    8000262a:	8526                	mv	a0,s1
    8000262c:	b0bff0ef          	jal	80002136 <setkilled>
    80002630:	a015                	j	80002654 <usertrap+0xa2>
    panic("usertrap: not from user mode");
    80002632:	00005517          	auipc	a0,0x5
    80002636:	c5e50513          	addi	a0,a0,-930 # 80007290 <etext+0x290>
    8000263a:	9b6fe0ef          	jal	800007f0 <panic>
    if (killed(p))
    8000263e:	b1dff0ef          	jal	8000215a <killed>
    80002642:	e90d                	bnez	a0,80002674 <usertrap+0xc2>
    p->trapframe->epc += 4;
    80002644:	6cb8                	ld	a4,88(s1)
    80002646:	6f1c                	ld	a5,24(a4)
    80002648:	0791                	addi	a5,a5,4
    8000264a:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    8000264c:	10016073          	csrsi	sstatus,2
    syscall();
    80002650:	22c000ef          	jal	8000287c <syscall>
  if (killed(p))
    80002654:	8526                	mv	a0,s1
    80002656:	b05ff0ef          	jal	8000215a <killed>
    8000265a:	ed15                	bnez	a0,80002696 <usertrap+0xe4>
  prepare_return();
    8000265c:	e1bff0ef          	jal	80002476 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002660:	68a8                	ld	a0,80(s1)
    80002662:	8131                	srli	a0,a0,0xc
}
    80002664:	57fd                	li	a5,-1
    80002666:	17fe                	slli	a5,a5,0x3f
    80002668:	8d5d                	or	a0,a0,a5
    8000266a:	60e2                	ld	ra,24(sp)
    8000266c:	6442                	ld	s0,16(sp)
    8000266e:	64a2                	ld	s1,8(sp)
    80002670:	6105                	addi	sp,sp,32
    80002672:	8082                	ret
      kexit(-1);
    80002674:	557d                	li	a0,-1
    80002676:	9b3ff0ef          	jal	80002028 <kexit>
    8000267a:	b7e9                	j	80002644 <usertrap+0x92>
  asm volatile("csrr %0, stval" : "=r"(x));
    8000267c:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002680:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002684:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002686:	0016b693          	seqz	a3,a3
    8000268a:	64ac                	ld	a1,72(s1)
    8000268c:	68a8                	ld	a0,80(s1)
    8000268e:	e0ffe0ef          	jal	8000149c <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002692:	f169                	bnez	a0,80002654 <usertrap+0xa2>
    80002694:	bf85                	j	80002604 <usertrap+0x52>
    kexit(-1);
    80002696:	557d                	li	a0,-1
    80002698:	991ff0ef          	jal	80002028 <kexit>
    8000269c:	b7c1                	j	8000265c <usertrap+0xaa>

000000008000269e <kerneltrap>:
{
    8000269e:	7179                	addi	sp,sp,-48
    800026a0:	f406                	sd	ra,40(sp)
    800026a2:	f022                	sd	s0,32(sp)
    800026a4:	ec26                	sd	s1,24(sp)
    800026a6:	e84a                	sd	s2,16(sp)
    800026a8:	e44e                	sd	s3,8(sp)
    800026aa:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    800026ac:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800026b0:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    800026b4:	142029f3          	csrr	s3,scause
  if ((sstatus & SSTATUS_SPP) == 0)
    800026b8:	1004f793          	andi	a5,s1,256
    800026bc:	c795                	beqz	a5,800026e8 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800026be:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800026c2:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800026c4:	eb85                	bnez	a5,800026f4 <kerneltrap+0x56>
  if ((which_dev = devintr()) == 0) {
    800026c6:	e79ff0ef          	jal	8000253e <devintr>
    800026ca:	c91d                	beqz	a0,80002700 <kerneltrap+0x62>
  if (which_dev == 2 && myproc() != 0){}
    800026cc:	4789                	li	a5,2
    800026ce:	04f50a63          	beq	a0,a5,80002722 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800026d2:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800026d6:	10049073          	csrw	sstatus,s1
}
    800026da:	70a2                	ld	ra,40(sp)
    800026dc:	7402                	ld	s0,32(sp)
    800026de:	64e2                	ld	s1,24(sp)
    800026e0:	6942                	ld	s2,16(sp)
    800026e2:	69a2                	ld	s3,8(sp)
    800026e4:	6145                	addi	sp,sp,48
    800026e6:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800026e8:	00005517          	auipc	a0,0x5
    800026ec:	c2050513          	addi	a0,a0,-992 # 80007308 <etext+0x308>
    800026f0:	900fe0ef          	jal	800007f0 <panic>
    panic("kerneltrap: interrupts enabled");
    800026f4:	00005517          	auipc	a0,0x5
    800026f8:	c3c50513          	addi	a0,a0,-964 # 80007330 <etext+0x330>
    800026fc:	8f4fe0ef          	jal	800007f0 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002700:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002704:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002708:	85ce                	mv	a1,s3
    8000270a:	00005517          	auipc	a0,0x5
    8000270e:	c4650513          	addi	a0,a0,-954 # 80007350 <etext+0x350>
    80002712:	df9fd0ef          	jal	8000050a <printk>
    panic("kerneltrap");
    80002716:	00005517          	auipc	a0,0x5
    8000271a:	c6250513          	addi	a0,a0,-926 # 80007378 <etext+0x378>
    8000271e:	8d2fe0ef          	jal	800007f0 <panic>
  if (which_dev == 2 && myproc() != 0){}
    80002722:	9c0ff0ef          	jal	800018e2 <myproc>
    80002726:	b775                	j	800026d2 <kerneltrap+0x34>

0000000080002728 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002728:	1101                	addi	sp,sp,-32
    8000272a:	ec06                	sd	ra,24(sp)
    8000272c:	e822                	sd	s0,16(sp)
    8000272e:	e426                	sd	s1,8(sp)
    80002730:	1000                	addi	s0,sp,32
    80002732:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002734:	9aeff0ef          	jal	800018e2 <myproc>
  switch (n) {
    80002738:	4795                	li	a5,5
    8000273a:	0497e163          	bltu	a5,s1,8000277c <argraw+0x54>
    8000273e:	048a                	slli	s1,s1,0x2
    80002740:	00005717          	auipc	a4,0x5
    80002744:	03870713          	addi	a4,a4,56 # 80007778 <states.0+0x30>
    80002748:	94ba                	add	s1,s1,a4
    8000274a:	409c                	lw	a5,0(s1)
    8000274c:	97ba                	add	a5,a5,a4
    8000274e:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002750:	6d3c                	ld	a5,88(a0)
    80002752:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002754:	60e2                	ld	ra,24(sp)
    80002756:	6442                	ld	s0,16(sp)
    80002758:	64a2                	ld	s1,8(sp)
    8000275a:	6105                	addi	sp,sp,32
    8000275c:	8082                	ret
    return p->trapframe->a1;
    8000275e:	6d3c                	ld	a5,88(a0)
    80002760:	7fa8                	ld	a0,120(a5)
    80002762:	bfcd                	j	80002754 <argraw+0x2c>
    return p->trapframe->a2;
    80002764:	6d3c                	ld	a5,88(a0)
    80002766:	63c8                	ld	a0,128(a5)
    80002768:	b7f5                	j	80002754 <argraw+0x2c>
    return p->trapframe->a3;
    8000276a:	6d3c                	ld	a5,88(a0)
    8000276c:	67c8                	ld	a0,136(a5)
    8000276e:	b7dd                	j	80002754 <argraw+0x2c>
    return p->trapframe->a4;
    80002770:	6d3c                	ld	a5,88(a0)
    80002772:	6bc8                	ld	a0,144(a5)
    80002774:	b7c5                	j	80002754 <argraw+0x2c>
    return p->trapframe->a5;
    80002776:	6d3c                	ld	a5,88(a0)
    80002778:	6fc8                	ld	a0,152(a5)
    8000277a:	bfe9                	j	80002754 <argraw+0x2c>
  panic("argraw");
    8000277c:	00005517          	auipc	a0,0x5
    80002780:	c0c50513          	addi	a0,a0,-1012 # 80007388 <etext+0x388>
    80002784:	86cfe0ef          	jal	800007f0 <panic>

0000000080002788 <fetchaddr>:
{
    80002788:	1101                	addi	sp,sp,-32
    8000278a:	ec06                	sd	ra,24(sp)
    8000278c:	e822                	sd	s0,16(sp)
    8000278e:	e426                	sd	s1,8(sp)
    80002790:	e04a                	sd	s2,0(sp)
    80002792:	1000                	addi	s0,sp,32
    80002794:	84aa                	mv	s1,a0
    80002796:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002798:	94aff0ef          	jal	800018e2 <myproc>
  if (addr >= p->sz ||
    8000279c:	652c                	ld	a1,72(a0)
    8000279e:	02b4f663          	bgeu	s1,a1,800027ca <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800027a2:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    800027a6:	02f5e463          	bltu	a1,a5,800027ce <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    800027aa:	4721                	li	a4,8
    800027ac:	86a6                	mv	a3,s1
    800027ae:	864a                	mv	a2,s2
    800027b0:	6928                	ld	a0,80(a0)
    800027b2:	e53fe0ef          	jal	80001604 <copyin>
    800027b6:	00a03533          	snez	a0,a0
    800027ba:	40a00533          	neg	a0,a0
}
    800027be:	60e2                	ld	ra,24(sp)
    800027c0:	6442                	ld	s0,16(sp)
    800027c2:	64a2                	ld	s1,8(sp)
    800027c4:	6902                	ld	s2,0(sp)
    800027c6:	6105                	addi	sp,sp,32
    800027c8:	8082                	ret
    return -1;
    800027ca:	557d                	li	a0,-1
    800027cc:	bfcd                	j	800027be <fetchaddr+0x36>
    800027ce:	557d                	li	a0,-1
    800027d0:	b7fd                	j	800027be <fetchaddr+0x36>

00000000800027d2 <fetchstr>:
{
    800027d2:	7179                	addi	sp,sp,-48
    800027d4:	f406                	sd	ra,40(sp)
    800027d6:	f022                	sd	s0,32(sp)
    800027d8:	ec26                	sd	s1,24(sp)
    800027da:	e84a                	sd	s2,16(sp)
    800027dc:	e44e                	sd	s3,8(sp)
    800027de:	1800                	addi	s0,sp,48
    800027e0:	892a                	mv	s2,a0
    800027e2:	84ae                	mv	s1,a1
    800027e4:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800027e6:	8fcff0ef          	jal	800018e2 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    800027ea:	874e                	mv	a4,s3
    800027ec:	86ca                	mv	a3,s2
    800027ee:	8626                	mv	a2,s1
    800027f0:	652c                	ld	a1,72(a0)
    800027f2:	6928                	ld	a0,80(a0)
    800027f4:	ea7fe0ef          	jal	8000169a <copyinstr>
    800027f8:	00054c63          	bltz	a0,80002810 <fetchstr+0x3e>
  return strlen(buf);
    800027fc:	8526                	mv	a0,s1
    800027fe:	e06fe0ef          	jal	80000e04 <strlen>
}
    80002802:	70a2                	ld	ra,40(sp)
    80002804:	7402                	ld	s0,32(sp)
    80002806:	64e2                	ld	s1,24(sp)
    80002808:	6942                	ld	s2,16(sp)
    8000280a:	69a2                	ld	s3,8(sp)
    8000280c:	6145                	addi	sp,sp,48
    8000280e:	8082                	ret
    return -1;
    80002810:	557d                	li	a0,-1
    80002812:	bfc5                	j	80002802 <fetchstr+0x30>

0000000080002814 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002814:	1101                	addi	sp,sp,-32
    80002816:	ec06                	sd	ra,24(sp)
    80002818:	e822                	sd	s0,16(sp)
    8000281a:	e426                	sd	s1,8(sp)
    8000281c:	1000                	addi	s0,sp,32
    8000281e:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002820:	f09ff0ef          	jal	80002728 <argraw>
    80002824:	c088                	sw	a0,0(s1)
}
    80002826:	60e2                	ld	ra,24(sp)
    80002828:	6442                	ld	s0,16(sp)
    8000282a:	64a2                	ld	s1,8(sp)
    8000282c:	6105                	addi	sp,sp,32
    8000282e:	8082                	ret

0000000080002830 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002830:	1101                	addi	sp,sp,-32
    80002832:	ec06                	sd	ra,24(sp)
    80002834:	e822                	sd	s0,16(sp)
    80002836:	e426                	sd	s1,8(sp)
    80002838:	1000                	addi	s0,sp,32
    8000283a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000283c:	eedff0ef          	jal	80002728 <argraw>
    80002840:	e088                	sd	a0,0(s1)
}
    80002842:	60e2                	ld	ra,24(sp)
    80002844:	6442                	ld	s0,16(sp)
    80002846:	64a2                	ld	s1,8(sp)
    80002848:	6105                	addi	sp,sp,32
    8000284a:	8082                	ret

000000008000284c <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000284c:	7179                	addi	sp,sp,-48
    8000284e:	f406                	sd	ra,40(sp)
    80002850:	f022                	sd	s0,32(sp)
    80002852:	ec26                	sd	s1,24(sp)
    80002854:	e84a                	sd	s2,16(sp)
    80002856:	1800                	addi	s0,sp,48
    80002858:	84ae                	mv	s1,a1
    8000285a:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    8000285c:	fd840593          	addi	a1,s0,-40
    80002860:	fd1ff0ef          	jal	80002830 <argaddr>
  return fetchstr(addr, buf, max);
    80002864:	864a                	mv	a2,s2
    80002866:	85a6                	mv	a1,s1
    80002868:	fd843503          	ld	a0,-40(s0)
    8000286c:	f67ff0ef          	jal	800027d2 <fetchstr>
}
    80002870:	70a2                	ld	ra,40(sp)
    80002872:	7402                	ld	s0,32(sp)
    80002874:	64e2                	ld	s1,24(sp)
    80002876:	6942                	ld	s2,16(sp)
    80002878:	6145                	addi	sp,sp,48
    8000287a:	8082                	ret

000000008000287c <syscall>:
  // clang-format on
};

void
syscall(void)
{
    8000287c:	1101                	addi	sp,sp,-32
    8000287e:	ec06                	sd	ra,24(sp)
    80002880:	e822                	sd	s0,16(sp)
    80002882:	e426                	sd	s1,8(sp)
    80002884:	e04a                	sd	s2,0(sp)
    80002886:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002888:	85aff0ef          	jal	800018e2 <myproc>
    8000288c:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    8000288e:	05853903          	ld	s2,88(a0)
    80002892:	0a893783          	ld	a5,168(s2)
    80002896:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    8000289a:	37fd                	addiw	a5,a5,-1
    8000289c:	4755                	li	a4,21
    8000289e:	00f76f63          	bltu	a4,a5,800028bc <syscall+0x40>
    800028a2:	00369713          	slli	a4,a3,0x3
    800028a6:	00005797          	auipc	a5,0x5
    800028aa:	eea78793          	addi	a5,a5,-278 # 80007790 <syscalls>
    800028ae:	97ba                	add	a5,a5,a4
    800028b0:	639c                	ld	a5,0(a5)
    800028b2:	c789                	beqz	a5,800028bc <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    800028b4:	9782                	jalr	a5
    800028b6:	06a93823          	sd	a0,112(s2)
    800028ba:	a829                	j	800028d4 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    800028bc:	15848613          	addi	a2,s1,344
    800028c0:	588c                	lw	a1,48(s1)
    800028c2:	00005517          	auipc	a0,0x5
    800028c6:	ace50513          	addi	a0,a0,-1330 # 80007390 <etext+0x390>
    800028ca:	c41fd0ef          	jal	8000050a <printk>
    p->trapframe->a0 = -1;
    800028ce:	6cbc                	ld	a5,88(s1)
    800028d0:	577d                	li	a4,-1
    800028d2:	fbb8                	sd	a4,112(a5)
  }
}
    800028d4:	60e2                	ld	ra,24(sp)
    800028d6:	6442                	ld	s0,16(sp)
    800028d8:	64a2                	ld	s1,8(sp)
    800028da:	6902                	ld	s2,0(sp)
    800028dc:	6105                	addi	sp,sp,32
    800028de:	8082                	ret

00000000800028e0 <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    800028e0:	1101                	addi	sp,sp,-32
    800028e2:	ec06                	sd	ra,24(sp)
    800028e4:	e822                	sd	s0,16(sp)
    800028e6:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    800028e8:	fec40593          	addi	a1,s0,-20
    800028ec:	4501                	li	a0,0
    800028ee:	f27ff0ef          	jal	80002814 <argint>
  kexit(n);
    800028f2:	fec42503          	lw	a0,-20(s0)
    800028f6:	f32ff0ef          	jal	80002028 <kexit>
  return 0; // not reached
}
    800028fa:	4501                	li	a0,0
    800028fc:	60e2                	ld	ra,24(sp)
    800028fe:	6442                	ld	s0,16(sp)
    80002900:	6105                	addi	sp,sp,32
    80002902:	8082                	ret

0000000080002904 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002904:	1141                	addi	sp,sp,-16
    80002906:	e406                	sd	ra,8(sp)
    80002908:	e022                	sd	s0,0(sp)
    8000290a:	0800                	addi	s0,sp,16
  return myproc()->pid;
    8000290c:	fd7fe0ef          	jal	800018e2 <myproc>
}
    80002910:	5908                	lw	a0,48(a0)
    80002912:	60a2                	ld	ra,8(sp)
    80002914:	6402                	ld	s0,0(sp)
    80002916:	0141                	addi	sp,sp,16
    80002918:	8082                	ret

000000008000291a <sys_fork>:

uint64
sys_fork(void)
{
    8000291a:	1141                	addi	sp,sp,-16
    8000291c:	e406                	sd	ra,8(sp)
    8000291e:	e022                	sd	s0,0(sp)
    80002920:	0800                	addi	s0,sp,16
  return kfork();
    80002922:	b26ff0ef          	jal	80001c48 <kfork>
}
    80002926:	60a2                	ld	ra,8(sp)
    80002928:	6402                	ld	s0,0(sp)
    8000292a:	0141                	addi	sp,sp,16
    8000292c:	8082                	ret

000000008000292e <sys_wait>:

uint64
sys_wait(void)
{
    8000292e:	1101                	addi	sp,sp,-32
    80002930:	ec06                	sd	ra,24(sp)
    80002932:	e822                	sd	s0,16(sp)
    80002934:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002936:	fe840593          	addi	a1,s0,-24
    8000293a:	4501                	li	a0,0
    8000293c:	ef5ff0ef          	jal	80002830 <argaddr>
  return kwait(p);
    80002940:	fe843503          	ld	a0,-24(s0)
    80002944:	841ff0ef          	jal	80002184 <kwait>
}
    80002948:	60e2                	ld	ra,24(sp)
    8000294a:	6442                	ld	s0,16(sp)
    8000294c:	6105                	addi	sp,sp,32
    8000294e:	8082                	ret

0000000080002950 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002950:	7179                	addi	sp,sp,-48
    80002952:	f406                	sd	ra,40(sp)
    80002954:	f022                	sd	s0,32(sp)
    80002956:	ec26                	sd	s1,24(sp)
    80002958:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    8000295a:	fd840593          	addi	a1,s0,-40
    8000295e:	4501                	li	a0,0
    80002960:	eb5ff0ef          	jal	80002814 <argint>
  argint(1, &t);
    80002964:	fdc40593          	addi	a1,s0,-36
    80002968:	4505                	li	a0,1
    8000296a:	eabff0ef          	jal	80002814 <argint>
  addr = myproc()->sz;
    8000296e:	f75fe0ef          	jal	800018e2 <myproc>
    80002972:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002974:	fdc42703          	lw	a4,-36(s0)
    80002978:	4785                	li	a5,1
    8000297a:	02f70763          	beq	a4,a5,800029a8 <sys_sbrk+0x58>
    8000297e:	fd842783          	lw	a5,-40(s0)
    80002982:	0207c363          	bltz	a5,800029a8 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002986:	97a6                	add	a5,a5,s1
    80002988:	0297ee63          	bltu	a5,s1,800029c4 <sys_sbrk+0x74>
      return -1;
    if (addr + n > TRAPFRAME)
    8000298c:	02000737          	lui	a4,0x2000
    80002990:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002992:	0736                	slli	a4,a4,0xd
    80002994:	02f76a63          	bltu	a4,a5,800029c8 <sys_sbrk+0x78>
      return -1;
    myproc()->sz += n;
    80002998:	f4bfe0ef          	jal	800018e2 <myproc>
    8000299c:	fd842703          	lw	a4,-40(s0)
    800029a0:	653c                	ld	a5,72(a0)
    800029a2:	97ba                	add	a5,a5,a4
    800029a4:	e53c                	sd	a5,72(a0)
    800029a6:	a039                	j	800029b4 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    800029a8:	fd842503          	lw	a0,-40(s0)
    800029ac:	a3aff0ef          	jal	80001be6 <growproc>
    800029b0:	00054863          	bltz	a0,800029c0 <sys_sbrk+0x70>
  }
  return addr;
}
    800029b4:	8526                	mv	a0,s1
    800029b6:	70a2                	ld	ra,40(sp)
    800029b8:	7402                	ld	s0,32(sp)
    800029ba:	64e2                	ld	s1,24(sp)
    800029bc:	6145                	addi	sp,sp,48
    800029be:	8082                	ret
      return -1;
    800029c0:	54fd                	li	s1,-1
    800029c2:	bfcd                	j	800029b4 <sys_sbrk+0x64>
      return -1;
    800029c4:	54fd                	li	s1,-1
    800029c6:	b7fd                	j	800029b4 <sys_sbrk+0x64>
      return -1;
    800029c8:	54fd                	li	s1,-1
    800029ca:	b7ed                	j	800029b4 <sys_sbrk+0x64>

00000000800029cc <sys_pause>:

uint64
sys_pause(void)
{
    800029cc:	7139                	addi	sp,sp,-64
    800029ce:	fc06                	sd	ra,56(sp)
    800029d0:	f822                	sd	s0,48(sp)
    800029d2:	ec4e                	sd	s3,24(sp)
    800029d4:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    800029d6:	fcc40593          	addi	a1,s0,-52
    800029da:	4501                	li	a0,0
    800029dc:	e39ff0ef          	jal	80002814 <argint>
  if (n < 0)
    800029e0:	fcc42783          	lw	a5,-52(s0)
    800029e4:	0607cf63          	bltz	a5,80002a62 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    800029e8:	00015517          	auipc	a0,0x15
    800029ec:	75050513          	addi	a0,a0,1872 # 80018138 <tickslock>
    800029f0:	9e0fe0ef          	jal	80000bd0 <acquire>
  ticks0 = ticks;
    800029f4:	00008997          	auipc	s3,0x8
    800029f8:	8149a983          	lw	s3,-2028(s3) # 8000a208 <ticks>
  while (ticks - ticks0 < n) {
    800029fc:	fcc42783          	lw	a5,-52(s0)
    80002a00:	c7a9                	beqz	a5,80002a4a <sys_pause+0x7e>
    80002a02:	f426                	sd	s1,40(sp)
    80002a04:	f04a                	sd	s2,32(sp)
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002a06:	00008917          	auipc	s2,0x8
    80002a0a:	80290913          	addi	s2,s2,-2046 # 8000a208 <ticks>
    release(&tickslock);
    80002a0e:	00015497          	auipc	s1,0x15
    80002a12:	72a48493          	addi	s1,s1,1834 # 80018138 <tickslock>
    if (killed(myproc())) {
    80002a16:	ecdfe0ef          	jal	800018e2 <myproc>
    80002a1a:	f40ff0ef          	jal	8000215a <killed>
    80002a1e:	e529                	bnez	a0,80002a68 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002a20:	854a                	mv	a0,s2
    80002a22:	cdeff0ef          	jal	80001f00 <sleep_prepare>
    release(&tickslock);
    80002a26:	8526                	mv	a0,s1
    80002a28:	a34fe0ef          	jal	80000c5c <release>
    sleep();
    80002a2c:	d10ff0ef          	jal	80001f3c <sleep>
    acquire(&tickslock);
    80002a30:	8526                	mv	a0,s1
    80002a32:	99efe0ef          	jal	80000bd0 <acquire>
  while (ticks - ticks0 < n) {
    80002a36:	00092783          	lw	a5,0(s2)
    80002a3a:	413787bb          	subw	a5,a5,s3
    80002a3e:	fcc42703          	lw	a4,-52(s0)
    80002a42:	fce7eae3          	bltu	a5,a4,80002a16 <sys_pause+0x4a>
    80002a46:	74a2                	ld	s1,40(sp)
    80002a48:	7902                	ld	s2,32(sp)
  }
  release(&tickslock);
    80002a4a:	00015517          	auipc	a0,0x15
    80002a4e:	6ee50513          	addi	a0,a0,1774 # 80018138 <tickslock>
    80002a52:	a0afe0ef          	jal	80000c5c <release>
  return 0;
    80002a56:	4501                	li	a0,0
}
    80002a58:	70e2                	ld	ra,56(sp)
    80002a5a:	7442                	ld	s0,48(sp)
    80002a5c:	69e2                	ld	s3,24(sp)
    80002a5e:	6121                	addi	sp,sp,64
    80002a60:	8082                	ret
    n = 0;
    80002a62:	fc042623          	sw	zero,-52(s0)
    80002a66:	b749                	j	800029e8 <sys_pause+0x1c>
      release(&tickslock);
    80002a68:	00015517          	auipc	a0,0x15
    80002a6c:	6d050513          	addi	a0,a0,1744 # 80018138 <tickslock>
    80002a70:	9ecfe0ef          	jal	80000c5c <release>
      return -1;
    80002a74:	557d                	li	a0,-1
    80002a76:	74a2                	ld	s1,40(sp)
    80002a78:	7902                	ld	s2,32(sp)
    80002a7a:	bff9                	j	80002a58 <sys_pause+0x8c>

0000000080002a7c <sys_kill>:

uint64
sys_kill(void)
{
    80002a7c:	1101                	addi	sp,sp,-32
    80002a7e:	ec06                	sd	ra,24(sp)
    80002a80:	e822                	sd	s0,16(sp)
    80002a82:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002a84:	fec40593          	addi	a1,s0,-20
    80002a88:	4501                	li	a0,0
    80002a8a:	d8bff0ef          	jal	80002814 <argint>
  return kkill(pid);
    80002a8e:	fec42503          	lw	a0,-20(s0)
    80002a92:	e38ff0ef          	jal	800020ca <kkill>
}
    80002a96:	60e2                	ld	ra,24(sp)
    80002a98:	6442                	ld	s0,16(sp)
    80002a9a:	6105                	addi	sp,sp,32
    80002a9c:	8082                	ret

0000000080002a9e <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002a9e:	1101                	addi	sp,sp,-32
    80002aa0:	ec06                	sd	ra,24(sp)
    80002aa2:	e822                	sd	s0,16(sp)
    80002aa4:	e426                	sd	s1,8(sp)
    80002aa6:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002aa8:	00015517          	auipc	a0,0x15
    80002aac:	69050513          	addi	a0,a0,1680 # 80018138 <tickslock>
    80002ab0:	920fe0ef          	jal	80000bd0 <acquire>
  xticks = ticks;
    80002ab4:	00007497          	auipc	s1,0x7
    80002ab8:	7544a483          	lw	s1,1876(s1) # 8000a208 <ticks>
  release(&tickslock);
    80002abc:	00015517          	auipc	a0,0x15
    80002ac0:	67c50513          	addi	a0,a0,1660 # 80018138 <tickslock>
    80002ac4:	998fe0ef          	jal	80000c5c <release>
  return xticks;
}
    80002ac8:	02049513          	slli	a0,s1,0x20
    80002acc:	9101                	srli	a0,a0,0x20
    80002ace:	60e2                	ld	ra,24(sp)
    80002ad0:	6442                	ld	s0,16(sp)
    80002ad2:	64a2                	ld	s1,8(sp)
    80002ad4:	6105                	addi	sp,sp,32
    80002ad6:	8082                	ret

0000000080002ad8 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002ad8:	7179                	addi	sp,sp,-48
    80002ada:	f406                	sd	ra,40(sp)
    80002adc:	f022                	sd	s0,32(sp)
    80002ade:	ec26                	sd	s1,24(sp)
    80002ae0:	e84a                	sd	s2,16(sp)
    80002ae2:	e44e                	sd	s3,8(sp)
    80002ae4:	e052                	sd	s4,0(sp)
    80002ae6:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002ae8:	00005597          	auipc	a1,0x5
    80002aec:	8c858593          	addi	a1,a1,-1848 # 800073b0 <etext+0x3b0>
    80002af0:	00015517          	auipc	a0,0x15
    80002af4:	66050513          	addi	a0,a0,1632 # 80018150 <bcache>
    80002af8:	862fe0ef          	jal	80000b5a <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002afc:	0001d797          	auipc	a5,0x1d
    80002b00:	65478793          	addi	a5,a5,1620 # 80020150 <bcache+0x8000>
    80002b04:	0001e717          	auipc	a4,0x1e
    80002b08:	8b470713          	addi	a4,a4,-1868 # 800203b8 <bcache+0x8268>
    80002b0c:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002b10:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002b14:	00015497          	auipc	s1,0x15
    80002b18:	65448493          	addi	s1,s1,1620 # 80018168 <bcache+0x18>
    b->next = bcache.head.next;
    80002b1c:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002b1e:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002b20:	00005a17          	auipc	s4,0x5
    80002b24:	898a0a13          	addi	s4,s4,-1896 # 800073b8 <etext+0x3b8>
    b->next = bcache.head.next;
    80002b28:	2b893783          	ld	a5,696(s2)
    80002b2c:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002b2e:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002b32:	85d2                	mv	a1,s4
    80002b34:	01048513          	addi	a0,s1,16
    80002b38:	414010ef          	jal	80003f4c <initsleeplock>
    bcache.head.next->prev = b;
    80002b3c:	2b893783          	ld	a5,696(s2)
    80002b40:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002b42:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002b46:	45848493          	addi	s1,s1,1112
    80002b4a:	fd349fe3          	bne	s1,s3,80002b28 <binit+0x50>
  }
}
    80002b4e:	70a2                	ld	ra,40(sp)
    80002b50:	7402                	ld	s0,32(sp)
    80002b52:	64e2                	ld	s1,24(sp)
    80002b54:	6942                	ld	s2,16(sp)
    80002b56:	69a2                	ld	s3,8(sp)
    80002b58:	6a02                	ld	s4,0(sp)
    80002b5a:	6145                	addi	sp,sp,48
    80002b5c:	8082                	ret

0000000080002b5e <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002b5e:	7179                	addi	sp,sp,-48
    80002b60:	f406                	sd	ra,40(sp)
    80002b62:	f022                	sd	s0,32(sp)
    80002b64:	ec26                	sd	s1,24(sp)
    80002b66:	e84a                	sd	s2,16(sp)
    80002b68:	e44e                	sd	s3,8(sp)
    80002b6a:	1800                	addi	s0,sp,48
    80002b6c:	892a                	mv	s2,a0
    80002b6e:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002b70:	00015517          	auipc	a0,0x15
    80002b74:	5e050513          	addi	a0,a0,1504 # 80018150 <bcache>
    80002b78:	858fe0ef          	jal	80000bd0 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002b7c:	0001e497          	auipc	s1,0x1e
    80002b80:	88c4b483          	ld	s1,-1908(s1) # 80020408 <bcache+0x82b8>
    80002b84:	0001e797          	auipc	a5,0x1e
    80002b88:	83478793          	addi	a5,a5,-1996 # 800203b8 <bcache+0x8268>
    80002b8c:	02f48b63          	beq	s1,a5,80002bc2 <bread+0x64>
    80002b90:	873e                	mv	a4,a5
    80002b92:	a021                	j	80002b9a <bread+0x3c>
    80002b94:	68a4                	ld	s1,80(s1)
    80002b96:	02e48663          	beq	s1,a4,80002bc2 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002b9a:	449c                	lw	a5,8(s1)
    80002b9c:	ff279ce3          	bne	a5,s2,80002b94 <bread+0x36>
    80002ba0:	44dc                	lw	a5,12(s1)
    80002ba2:	ff3799e3          	bne	a5,s3,80002b94 <bread+0x36>
      b->refcnt++;
    80002ba6:	40bc                	lw	a5,64(s1)
    80002ba8:	2785                	addiw	a5,a5,1
    80002baa:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002bac:	00015517          	auipc	a0,0x15
    80002bb0:	5a450513          	addi	a0,a0,1444 # 80018150 <bcache>
    80002bb4:	8a8fe0ef          	jal	80000c5c <release>
      acquiresleep(&b->lock);
    80002bb8:	01048513          	addi	a0,s1,16
    80002bbc:	3c6010ef          	jal	80003f82 <acquiresleep>
      return b;
    80002bc0:	a889                	j	80002c12 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002bc2:	0001e497          	auipc	s1,0x1e
    80002bc6:	83e4b483          	ld	s1,-1986(s1) # 80020400 <bcache+0x82b0>
    80002bca:	0001d797          	auipc	a5,0x1d
    80002bce:	7ee78793          	addi	a5,a5,2030 # 800203b8 <bcache+0x8268>
    80002bd2:	00f48863          	beq	s1,a5,80002be2 <bread+0x84>
    80002bd6:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002bd8:	40bc                	lw	a5,64(s1)
    80002bda:	cb91                	beqz	a5,80002bee <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002bdc:	64a4                	ld	s1,72(s1)
    80002bde:	fee49de3          	bne	s1,a4,80002bd8 <bread+0x7a>
  panic("bget: no buffers");
    80002be2:	00004517          	auipc	a0,0x4
    80002be6:	7de50513          	addi	a0,a0,2014 # 800073c0 <etext+0x3c0>
    80002bea:	c07fd0ef          	jal	800007f0 <panic>
      b->dev = dev;
    80002bee:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002bf2:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002bf6:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002bfa:	4785                	li	a5,1
    80002bfc:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002bfe:	00015517          	auipc	a0,0x15
    80002c02:	55250513          	addi	a0,a0,1362 # 80018150 <bcache>
    80002c06:	856fe0ef          	jal	80000c5c <release>
      acquiresleep(&b->lock);
    80002c0a:	01048513          	addi	a0,s1,16
    80002c0e:	374010ef          	jal	80003f82 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002c12:	409c                	lw	a5,0(s1)
    80002c14:	cb89                	beqz	a5,80002c26 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002c16:	8526                	mv	a0,s1
    80002c18:	70a2                	ld	ra,40(sp)
    80002c1a:	7402                	ld	s0,32(sp)
    80002c1c:	64e2                	ld	s1,24(sp)
    80002c1e:	6942                	ld	s2,16(sp)
    80002c20:	69a2                	ld	s3,8(sp)
    80002c22:	6145                	addi	sp,sp,48
    80002c24:	8082                	ret
    virtio_disk_rw(b, 0);
    80002c26:	4581                	li	a1,0
    80002c28:	8526                	mv	a0,s1
    80002c2a:	49f020ef          	jal	800058c8 <virtio_disk_rw>
    b->valid = 1;
    80002c2e:	4785                	li	a5,1
    80002c30:	c09c                	sw	a5,0(s1)
  return b;
    80002c32:	b7d5                	j	80002c16 <bread+0xb8>

0000000080002c34 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002c34:	1101                	addi	sp,sp,-32
    80002c36:	ec06                	sd	ra,24(sp)
    80002c38:	e822                	sd	s0,16(sp)
    80002c3a:	e426                	sd	s1,8(sp)
    80002c3c:	1000                	addi	s0,sp,32
    80002c3e:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002c40:	0541                	addi	a0,a0,16
    80002c42:	3cc010ef          	jal	8000400e <holdingsleep>
    80002c46:	c911                	beqz	a0,80002c5a <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002c48:	4585                	li	a1,1
    80002c4a:	8526                	mv	a0,s1
    80002c4c:	47d020ef          	jal	800058c8 <virtio_disk_rw>
}
    80002c50:	60e2                	ld	ra,24(sp)
    80002c52:	6442                	ld	s0,16(sp)
    80002c54:	64a2                	ld	s1,8(sp)
    80002c56:	6105                	addi	sp,sp,32
    80002c58:	8082                	ret
    panic("bwrite");
    80002c5a:	00004517          	auipc	a0,0x4
    80002c5e:	77e50513          	addi	a0,a0,1918 # 800073d8 <etext+0x3d8>
    80002c62:	b8ffd0ef          	jal	800007f0 <panic>

0000000080002c66 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002c66:	1101                	addi	sp,sp,-32
    80002c68:	ec06                	sd	ra,24(sp)
    80002c6a:	e822                	sd	s0,16(sp)
    80002c6c:	e426                	sd	s1,8(sp)
    80002c6e:	e04a                	sd	s2,0(sp)
    80002c70:	1000                	addi	s0,sp,32
    80002c72:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002c74:	01050913          	addi	s2,a0,16
    80002c78:	854a                	mv	a0,s2
    80002c7a:	394010ef          	jal	8000400e <holdingsleep>
    80002c7e:	c135                	beqz	a0,80002ce2 <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002c80:	854a                	mv	a0,s2
    80002c82:	354010ef          	jal	80003fd6 <releasesleep>

  acquire(&bcache.lock);
    80002c86:	00015517          	auipc	a0,0x15
    80002c8a:	4ca50513          	addi	a0,a0,1226 # 80018150 <bcache>
    80002c8e:	f43fd0ef          	jal	80000bd0 <acquire>
  b->refcnt--;
    80002c92:	40bc                	lw	a5,64(s1)
    80002c94:	37fd                	addiw	a5,a5,-1
    80002c96:	0007871b          	sext.w	a4,a5
    80002c9a:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002c9c:	e71d                	bnez	a4,80002cca <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002c9e:	68b8                	ld	a4,80(s1)
    80002ca0:	64bc                	ld	a5,72(s1)
    80002ca2:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002ca4:	68b8                	ld	a4,80(s1)
    80002ca6:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002ca8:	0001d797          	auipc	a5,0x1d
    80002cac:	4a878793          	addi	a5,a5,1192 # 80020150 <bcache+0x8000>
    80002cb0:	2b87b703          	ld	a4,696(a5)
    80002cb4:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002cb6:	0001d717          	auipc	a4,0x1d
    80002cba:	70270713          	addi	a4,a4,1794 # 800203b8 <bcache+0x8268>
    80002cbe:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002cc0:	2b87b703          	ld	a4,696(a5)
    80002cc4:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002cc6:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80002cca:	00015517          	auipc	a0,0x15
    80002cce:	48650513          	addi	a0,a0,1158 # 80018150 <bcache>
    80002cd2:	f8bfd0ef          	jal	80000c5c <release>
}
    80002cd6:	60e2                	ld	ra,24(sp)
    80002cd8:	6442                	ld	s0,16(sp)
    80002cda:	64a2                	ld	s1,8(sp)
    80002cdc:	6902                	ld	s2,0(sp)
    80002cde:	6105                	addi	sp,sp,32
    80002ce0:	8082                	ret
    panic("brelse");
    80002ce2:	00004517          	auipc	a0,0x4
    80002ce6:	6fe50513          	addi	a0,a0,1790 # 800073e0 <etext+0x3e0>
    80002cea:	b07fd0ef          	jal	800007f0 <panic>

0000000080002cee <bpin>:

void
bpin(struct buf *b)
{
    80002cee:	1101                	addi	sp,sp,-32
    80002cf0:	ec06                	sd	ra,24(sp)
    80002cf2:	e822                	sd	s0,16(sp)
    80002cf4:	e426                	sd	s1,8(sp)
    80002cf6:	1000                	addi	s0,sp,32
    80002cf8:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002cfa:	00015517          	auipc	a0,0x15
    80002cfe:	45650513          	addi	a0,a0,1110 # 80018150 <bcache>
    80002d02:	ecffd0ef          	jal	80000bd0 <acquire>
  b->refcnt++;
    80002d06:	40bc                	lw	a5,64(s1)
    80002d08:	2785                	addiw	a5,a5,1
    80002d0a:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002d0c:	00015517          	auipc	a0,0x15
    80002d10:	44450513          	addi	a0,a0,1092 # 80018150 <bcache>
    80002d14:	f49fd0ef          	jal	80000c5c <release>
}
    80002d18:	60e2                	ld	ra,24(sp)
    80002d1a:	6442                	ld	s0,16(sp)
    80002d1c:	64a2                	ld	s1,8(sp)
    80002d1e:	6105                	addi	sp,sp,32
    80002d20:	8082                	ret

0000000080002d22 <bunpin>:

void
bunpin(struct buf *b)
{
    80002d22:	1101                	addi	sp,sp,-32
    80002d24:	ec06                	sd	ra,24(sp)
    80002d26:	e822                	sd	s0,16(sp)
    80002d28:	e426                	sd	s1,8(sp)
    80002d2a:	1000                	addi	s0,sp,32
    80002d2c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002d2e:	00015517          	auipc	a0,0x15
    80002d32:	42250513          	addi	a0,a0,1058 # 80018150 <bcache>
    80002d36:	e9bfd0ef          	jal	80000bd0 <acquire>
  b->refcnt--;
    80002d3a:	40bc                	lw	a5,64(s1)
    80002d3c:	37fd                	addiw	a5,a5,-1
    80002d3e:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002d40:	00015517          	auipc	a0,0x15
    80002d44:	41050513          	addi	a0,a0,1040 # 80018150 <bcache>
    80002d48:	f15fd0ef          	jal	80000c5c <release>
}
    80002d4c:	60e2                	ld	ra,24(sp)
    80002d4e:	6442                	ld	s0,16(sp)
    80002d50:	64a2                	ld	s1,8(sp)
    80002d52:	6105                	addi	sp,sp,32
    80002d54:	8082                	ret

0000000080002d56 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002d56:	1101                	addi	sp,sp,-32
    80002d58:	ec06                	sd	ra,24(sp)
    80002d5a:	e822                	sd	s0,16(sp)
    80002d5c:	e426                	sd	s1,8(sp)
    80002d5e:	e04a                	sd	s2,0(sp)
    80002d60:	1000                	addi	s0,sp,32
    80002d62:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002d64:	00d5d59b          	srliw	a1,a1,0xd
    80002d68:	0001e797          	auipc	a5,0x1e
    80002d6c:	ac47a783          	lw	a5,-1340(a5) # 8002082c <sb+0x1c>
    80002d70:	9dbd                	addw	a1,a1,a5
    80002d72:	dedff0ef          	jal	80002b5e <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002d76:	0074f713          	andi	a4,s1,7
    80002d7a:	4785                	li	a5,1
    80002d7c:	00e797bb          	sllw	a5,a5,a4
  if ((bp->data[bi / 8] & m) == 0)
    80002d80:	14ce                	slli	s1,s1,0x33
    80002d82:	90d9                	srli	s1,s1,0x36
    80002d84:	00950733          	add	a4,a0,s1
    80002d88:	05874703          	lbu	a4,88(a4)
    80002d8c:	00e7f6b3          	and	a3,a5,a4
    80002d90:	c29d                	beqz	a3,80002db6 <bfree+0x60>
    80002d92:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80002d94:	94aa                	add	s1,s1,a0
    80002d96:	fff7c793          	not	a5,a5
    80002d9a:	8f7d                	and	a4,a4,a5
    80002d9c:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002da0:	07a010ef          	jal	80003e1a <log_write>
  brelse(bp);
    80002da4:	854a                	mv	a0,s2
    80002da6:	ec1ff0ef          	jal	80002c66 <brelse>
}
    80002daa:	60e2                	ld	ra,24(sp)
    80002dac:	6442                	ld	s0,16(sp)
    80002dae:	64a2                	ld	s1,8(sp)
    80002db0:	6902                	ld	s2,0(sp)
    80002db2:	6105                	addi	sp,sp,32
    80002db4:	8082                	ret
    panic("freeing free block");
    80002db6:	00004517          	auipc	a0,0x4
    80002dba:	63250513          	addi	a0,a0,1586 # 800073e8 <etext+0x3e8>
    80002dbe:	a33fd0ef          	jal	800007f0 <panic>

0000000080002dc2 <balloc>:
{
    80002dc2:	711d                	addi	sp,sp,-96
    80002dc4:	ec86                	sd	ra,88(sp)
    80002dc6:	e8a2                	sd	s0,80(sp)
    80002dc8:	e4a6                	sd	s1,72(sp)
    80002dca:	1080                	addi	s0,sp,96
  for (b = 0; b < sb.size; b += BPB) {
    80002dcc:	0001e797          	auipc	a5,0x1e
    80002dd0:	a487a783          	lw	a5,-1464(a5) # 80020814 <sb+0x4>
    80002dd4:	0e078f63          	beqz	a5,80002ed2 <balloc+0x110>
    80002dd8:	e0ca                	sd	s2,64(sp)
    80002dda:	fc4e                	sd	s3,56(sp)
    80002ddc:	f852                	sd	s4,48(sp)
    80002dde:	f456                	sd	s5,40(sp)
    80002de0:	f05a                	sd	s6,32(sp)
    80002de2:	ec5e                	sd	s7,24(sp)
    80002de4:	e862                	sd	s8,16(sp)
    80002de6:	e466                	sd	s9,8(sp)
    80002de8:	8baa                	mv	s7,a0
    80002dea:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002dec:	0001eb17          	auipc	s6,0x1e
    80002df0:	a24b0b13          	addi	s6,s6,-1500 # 80020810 <sb>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002df4:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002df6:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002df8:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    80002dfa:	6c89                	lui	s9,0x2
    80002dfc:	a0b5                	j	80002e68 <balloc+0xa6>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80002dfe:	97ca                	add	a5,a5,s2
    80002e00:	8e55                	or	a2,a2,a3
    80002e02:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002e06:	854a                	mv	a0,s2
    80002e08:	012010ef          	jal	80003e1a <log_write>
        brelse(bp);
    80002e0c:	854a                	mv	a0,s2
    80002e0e:	e59ff0ef          	jal	80002c66 <brelse>
  bp = bread(dev, bno);
    80002e12:	85a6                	mv	a1,s1
    80002e14:	855e                	mv	a0,s7
    80002e16:	d49ff0ef          	jal	80002b5e <bread>
    80002e1a:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002e1c:	40000613          	li	a2,1024
    80002e20:	4581                	li	a1,0
    80002e22:	05850513          	addi	a0,a0,88
    80002e26:	e6ffd0ef          	jal	80000c94 <memset>
  log_write(bp);
    80002e2a:	854a                	mv	a0,s2
    80002e2c:	7ef000ef          	jal	80003e1a <log_write>
  brelse(bp);
    80002e30:	854a                	mv	a0,s2
    80002e32:	e35ff0ef          	jal	80002c66 <brelse>
}
    80002e36:	6906                	ld	s2,64(sp)
    80002e38:	79e2                	ld	s3,56(sp)
    80002e3a:	7a42                	ld	s4,48(sp)
    80002e3c:	7aa2                	ld	s5,40(sp)
    80002e3e:	7b02                	ld	s6,32(sp)
    80002e40:	6be2                	ld	s7,24(sp)
    80002e42:	6c42                	ld	s8,16(sp)
    80002e44:	6ca2                	ld	s9,8(sp)
}
    80002e46:	8526                	mv	a0,s1
    80002e48:	60e6                	ld	ra,88(sp)
    80002e4a:	6446                	ld	s0,80(sp)
    80002e4c:	64a6                	ld	s1,72(sp)
    80002e4e:	6125                	addi	sp,sp,96
    80002e50:	8082                	ret
    brelse(bp);
    80002e52:	854a                	mv	a0,s2
    80002e54:	e13ff0ef          	jal	80002c66 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80002e58:	015c87bb          	addw	a5,s9,s5
    80002e5c:	00078a9b          	sext.w	s5,a5
    80002e60:	004b2703          	lw	a4,4(s6)
    80002e64:	04eaff63          	bgeu	s5,a4,80002ec2 <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80002e68:	41fad79b          	sraiw	a5,s5,0x1f
    80002e6c:	0137d79b          	srliw	a5,a5,0x13
    80002e70:	015787bb          	addw	a5,a5,s5
    80002e74:	40d7d79b          	sraiw	a5,a5,0xd
    80002e78:	01cb2583          	lw	a1,28(s6)
    80002e7c:	9dbd                	addw	a1,a1,a5
    80002e7e:	855e                	mv	a0,s7
    80002e80:	cdfff0ef          	jal	80002b5e <bread>
    80002e84:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002e86:	004b2503          	lw	a0,4(s6)
    80002e8a:	000a849b          	sext.w	s1,s5
    80002e8e:	8762                	mv	a4,s8
    80002e90:	fca4f1e3          	bgeu	s1,a0,80002e52 <balloc+0x90>
      m = 1 << (bi % 8);
    80002e94:	00777693          	andi	a3,a4,7
    80002e98:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80002e9c:	41f7579b          	sraiw	a5,a4,0x1f
    80002ea0:	01d7d79b          	srliw	a5,a5,0x1d
    80002ea4:	9fb9                	addw	a5,a5,a4
    80002ea6:	4037d79b          	sraiw	a5,a5,0x3
    80002eaa:	00f90633          	add	a2,s2,a5
    80002eae:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80002eb2:	00c6f5b3          	and	a1,a3,a2
    80002eb6:	d5a1                	beqz	a1,80002dfe <balloc+0x3c>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002eb8:	2705                	addiw	a4,a4,1
    80002eba:	2485                	addiw	s1,s1,1
    80002ebc:	fd471ae3          	bne	a4,s4,80002e90 <balloc+0xce>
    80002ec0:	bf49                	j	80002e52 <balloc+0x90>
    80002ec2:	6906                	ld	s2,64(sp)
    80002ec4:	79e2                	ld	s3,56(sp)
    80002ec6:	7a42                	ld	s4,48(sp)
    80002ec8:	7aa2                	ld	s5,40(sp)
    80002eca:	7b02                	ld	s6,32(sp)
    80002ecc:	6be2                	ld	s7,24(sp)
    80002ece:	6c42                	ld	s8,16(sp)
    80002ed0:	6ca2                	ld	s9,8(sp)
  printk("balloc: out of blocks\n");
    80002ed2:	00004517          	auipc	a0,0x4
    80002ed6:	52e50513          	addi	a0,a0,1326 # 80007400 <etext+0x400>
    80002eda:	e30fd0ef          	jal	8000050a <printk>
  return 0;
    80002ede:	4481                	li	s1,0
    80002ee0:	b79d                	j	80002e46 <balloc+0x84>

0000000080002ee2 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002ee2:	7179                	addi	sp,sp,-48
    80002ee4:	f406                	sd	ra,40(sp)
    80002ee6:	f022                	sd	s0,32(sp)
    80002ee8:	ec26                	sd	s1,24(sp)
    80002eea:	e84a                	sd	s2,16(sp)
    80002eec:	e44e                	sd	s3,8(sp)
    80002eee:	1800                	addi	s0,sp,48
    80002ef0:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    80002ef2:	47ad                	li	a5,11
    80002ef4:	02b7e663          	bltu	a5,a1,80002f20 <bmap+0x3e>
    if ((addr = ip->addrs[bn]) == 0) {
    80002ef8:	02059793          	slli	a5,a1,0x20
    80002efc:	01e7d593          	srli	a1,a5,0x1e
    80002f00:	00b504b3          	add	s1,a0,a1
    80002f04:	0504a903          	lw	s2,80(s1)
    80002f08:	06091a63          	bnez	s2,80002f7c <bmap+0x9a>
      addr = balloc(ip->dev);
    80002f0c:	4108                	lw	a0,0(a0)
    80002f0e:	eb5ff0ef          	jal	80002dc2 <balloc>
    80002f12:	0005091b          	sext.w	s2,a0
      if (addr == 0)
    80002f16:	06090363          	beqz	s2,80002f7c <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    80002f1a:	0524a823          	sw	s2,80(s1)
    80002f1e:	a8b9                	j	80002f7c <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80002f20:	ff45849b          	addiw	s1,a1,-12
    80002f24:	0004871b          	sext.w	a4,s1

  if (bn < NINDIRECT) {
    80002f28:	0ff00793          	li	a5,255
    80002f2c:	06e7ee63          	bltu	a5,a4,80002fa8 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80002f30:	08052903          	lw	s2,128(a0)
    80002f34:	00091d63          	bnez	s2,80002f4e <bmap+0x6c>
      addr = balloc(ip->dev);
    80002f38:	4108                	lw	a0,0(a0)
    80002f3a:	e89ff0ef          	jal	80002dc2 <balloc>
    80002f3e:	0005091b          	sext.w	s2,a0
      if (addr == 0)
    80002f42:	02090d63          	beqz	s2,80002f7c <bmap+0x9a>
    80002f46:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002f48:	0929a023          	sw	s2,128(s3)
    80002f4c:	a011                	j	80002f50 <bmap+0x6e>
    80002f4e:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80002f50:	85ca                	mv	a1,s2
    80002f52:	0009a503          	lw	a0,0(s3)
    80002f56:	c09ff0ef          	jal	80002b5e <bread>
    80002f5a:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    80002f5c:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    80002f60:	02049713          	slli	a4,s1,0x20
    80002f64:	01e75593          	srli	a1,a4,0x1e
    80002f68:	00b784b3          	add	s1,a5,a1
    80002f6c:	0004a903          	lw	s2,0(s1)
    80002f70:	00090e63          	beqz	s2,80002f8c <bmap+0xaa>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002f74:	8552                	mv	a0,s4
    80002f76:	cf1ff0ef          	jal	80002c66 <brelse>
    return addr;
    80002f7a:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80002f7c:	854a                	mv	a0,s2
    80002f7e:	70a2                	ld	ra,40(sp)
    80002f80:	7402                	ld	s0,32(sp)
    80002f82:	64e2                	ld	s1,24(sp)
    80002f84:	6942                	ld	s2,16(sp)
    80002f86:	69a2                	ld	s3,8(sp)
    80002f88:	6145                	addi	sp,sp,48
    80002f8a:	8082                	ret
      addr = balloc(ip->dev);
    80002f8c:	0009a503          	lw	a0,0(s3)
    80002f90:	e33ff0ef          	jal	80002dc2 <balloc>
    80002f94:	0005091b          	sext.w	s2,a0
      if (addr) {
    80002f98:	fc090ee3          	beqz	s2,80002f74 <bmap+0x92>
        a[bn] = addr;
    80002f9c:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80002fa0:	8552                	mv	a0,s4
    80002fa2:	679000ef          	jal	80003e1a <log_write>
    80002fa6:	b7f9                	j	80002f74 <bmap+0x92>
    80002fa8:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80002faa:	00004517          	auipc	a0,0x4
    80002fae:	46e50513          	addi	a0,a0,1134 # 80007418 <etext+0x418>
    80002fb2:	83ffd0ef          	jal	800007f0 <panic>

0000000080002fb6 <iget>:
{
    80002fb6:	7179                	addi	sp,sp,-48
    80002fb8:	f406                	sd	ra,40(sp)
    80002fba:	f022                	sd	s0,32(sp)
    80002fbc:	ec26                	sd	s1,24(sp)
    80002fbe:	e84a                	sd	s2,16(sp)
    80002fc0:	e44e                	sd	s3,8(sp)
    80002fc2:	e052                	sd	s4,0(sp)
    80002fc4:	1800                	addi	s0,sp,48
    80002fc6:	89aa                	mv	s3,a0
    80002fc8:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80002fca:	0001e517          	auipc	a0,0x1e
    80002fce:	86650513          	addi	a0,a0,-1946 # 80020830 <itable>
    80002fd2:	bfffd0ef          	jal	80000bd0 <acquire>
  empty = 0;
    80002fd6:	4901                	li	s2,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80002fd8:	0001e497          	auipc	s1,0x1e
    80002fdc:	87048493          	addi	s1,s1,-1936 # 80020848 <itable+0x18>
    80002fe0:	0001f697          	auipc	a3,0x1f
    80002fe4:	2f868693          	addi	a3,a3,760 # 800222d8 <log>
    80002fe8:	a039                	j	80002ff6 <iget+0x40>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80002fea:	02090963          	beqz	s2,8000301c <iget+0x66>
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80002fee:	08848493          	addi	s1,s1,136
    80002ff2:	02d48863          	beq	s1,a3,80003022 <iget+0x6c>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80002ff6:	449c                	lw	a5,8(s1)
    80002ff8:	fef059e3          	blez	a5,80002fea <iget+0x34>
    80002ffc:	4098                	lw	a4,0(s1)
    80002ffe:	ff3716e3          	bne	a4,s3,80002fea <iget+0x34>
    80003002:	40d8                	lw	a4,4(s1)
    80003004:	ff4713e3          	bne	a4,s4,80002fea <iget+0x34>
      ip->ref++;
    80003008:	2785                	addiw	a5,a5,1
    8000300a:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    8000300c:	0001e517          	auipc	a0,0x1e
    80003010:	82450513          	addi	a0,a0,-2012 # 80020830 <itable>
    80003014:	c49fd0ef          	jal	80000c5c <release>
      return ip;
    80003018:	8926                	mv	s2,s1
    8000301a:	a02d                	j	80003044 <iget+0x8e>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    8000301c:	fbe9                	bnez	a5,80002fee <iget+0x38>
      empty = ip;
    8000301e:	8926                	mv	s2,s1
    80003020:	b7f9                	j	80002fee <iget+0x38>
  if (empty == 0)
    80003022:	02090a63          	beqz	s2,80003056 <iget+0xa0>
  ip->dev = dev;
    80003026:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    8000302a:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000302e:	4785                	li	a5,1
    80003030:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003034:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003038:	0001d517          	auipc	a0,0x1d
    8000303c:	7f850513          	addi	a0,a0,2040 # 80020830 <itable>
    80003040:	c1dfd0ef          	jal	80000c5c <release>
}
    80003044:	854a                	mv	a0,s2
    80003046:	70a2                	ld	ra,40(sp)
    80003048:	7402                	ld	s0,32(sp)
    8000304a:	64e2                	ld	s1,24(sp)
    8000304c:	6942                	ld	s2,16(sp)
    8000304e:	69a2                	ld	s3,8(sp)
    80003050:	6a02                	ld	s4,0(sp)
    80003052:	6145                	addi	sp,sp,48
    80003054:	8082                	ret
    panic("iget: no inodes");
    80003056:	00004517          	auipc	a0,0x4
    8000305a:	3da50513          	addi	a0,a0,986 # 80007430 <etext+0x430>
    8000305e:	f92fd0ef          	jal	800007f0 <panic>

0000000080003062 <iinit>:
{
    80003062:	7179                	addi	sp,sp,-48
    80003064:	f406                	sd	ra,40(sp)
    80003066:	f022                	sd	s0,32(sp)
    80003068:	ec26                	sd	s1,24(sp)
    8000306a:	e84a                	sd	s2,16(sp)
    8000306c:	e44e                	sd	s3,8(sp)
    8000306e:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003070:	00004597          	auipc	a1,0x4
    80003074:	3d058593          	addi	a1,a1,976 # 80007440 <etext+0x440>
    80003078:	0001d517          	auipc	a0,0x1d
    8000307c:	7b850513          	addi	a0,a0,1976 # 80020830 <itable>
    80003080:	adbfd0ef          	jal	80000b5a <initlock>
  for (i = 0; i < NINODE; i++) {
    80003084:	0001d497          	auipc	s1,0x1d
    80003088:	7d448493          	addi	s1,s1,2004 # 80020858 <itable+0x28>
    8000308c:	0001f997          	auipc	s3,0x1f
    80003090:	25c98993          	addi	s3,s3,604 # 800222e8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003094:	00004917          	auipc	s2,0x4
    80003098:	3b490913          	addi	s2,s2,948 # 80007448 <etext+0x448>
    8000309c:	85ca                	mv	a1,s2
    8000309e:	8526                	mv	a0,s1
    800030a0:	6ad000ef          	jal	80003f4c <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800030a4:	08848493          	addi	s1,s1,136
    800030a8:	ff349ae3          	bne	s1,s3,8000309c <iinit+0x3a>
}
    800030ac:	70a2                	ld	ra,40(sp)
    800030ae:	7402                	ld	s0,32(sp)
    800030b0:	64e2                	ld	s1,24(sp)
    800030b2:	6942                	ld	s2,16(sp)
    800030b4:	69a2                	ld	s3,8(sp)
    800030b6:	6145                	addi	sp,sp,48
    800030b8:	8082                	ret

00000000800030ba <ialloc>:
{
    800030ba:	7139                	addi	sp,sp,-64
    800030bc:	fc06                	sd	ra,56(sp)
    800030be:	f822                	sd	s0,48(sp)
    800030c0:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    800030c2:	0001d717          	auipc	a4,0x1d
    800030c6:	75a72703          	lw	a4,1882(a4) # 8002081c <sb+0xc>
    800030ca:	4785                	li	a5,1
    800030cc:	06e7f063          	bgeu	a5,a4,8000312c <ialloc+0x72>
    800030d0:	f426                	sd	s1,40(sp)
    800030d2:	f04a                	sd	s2,32(sp)
    800030d4:	ec4e                	sd	s3,24(sp)
    800030d6:	e852                	sd	s4,16(sp)
    800030d8:	e456                	sd	s5,8(sp)
    800030da:	e05a                	sd	s6,0(sp)
    800030dc:	8aaa                	mv	s5,a0
    800030de:	8b2e                	mv	s6,a1
    800030e0:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800030e2:	0001da17          	auipc	s4,0x1d
    800030e6:	72ea0a13          	addi	s4,s4,1838 # 80020810 <sb>
    800030ea:	00495593          	srli	a1,s2,0x4
    800030ee:	018a2783          	lw	a5,24(s4)
    800030f2:	9dbd                	addw	a1,a1,a5
    800030f4:	8556                	mv	a0,s5
    800030f6:	a69ff0ef          	jal	80002b5e <bread>
    800030fa:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800030fc:	05850993          	addi	s3,a0,88
    80003100:	00f97793          	andi	a5,s2,15
    80003104:	079a                	slli	a5,a5,0x6
    80003106:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    80003108:	00099783          	lh	a5,0(s3)
    8000310c:	cb9d                	beqz	a5,80003142 <ialloc+0x88>
    brelse(bp);
    8000310e:	b59ff0ef          	jal	80002c66 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003112:	0905                	addi	s2,s2,1
    80003114:	00ca2703          	lw	a4,12(s4)
    80003118:	0009079b          	sext.w	a5,s2
    8000311c:	fce7e7e3          	bltu	a5,a4,800030ea <ialloc+0x30>
    80003120:	74a2                	ld	s1,40(sp)
    80003122:	7902                	ld	s2,32(sp)
    80003124:	69e2                	ld	s3,24(sp)
    80003126:	6a42                	ld	s4,16(sp)
    80003128:	6aa2                	ld	s5,8(sp)
    8000312a:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    8000312c:	00004517          	auipc	a0,0x4
    80003130:	32450513          	addi	a0,a0,804 # 80007450 <etext+0x450>
    80003134:	bd6fd0ef          	jal	8000050a <printk>
  return 0;
    80003138:	4501                	li	a0,0
}
    8000313a:	70e2                	ld	ra,56(sp)
    8000313c:	7442                	ld	s0,48(sp)
    8000313e:	6121                	addi	sp,sp,64
    80003140:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003142:	04000613          	li	a2,64
    80003146:	4581                	li	a1,0
    80003148:	854e                	mv	a0,s3
    8000314a:	b4bfd0ef          	jal	80000c94 <memset>
      dip->type = type;
    8000314e:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003152:	8526                	mv	a0,s1
    80003154:	4c7000ef          	jal	80003e1a <log_write>
      brelse(bp);
    80003158:	8526                	mv	a0,s1
    8000315a:	b0dff0ef          	jal	80002c66 <brelse>
      return iget(dev, inum);
    8000315e:	0009059b          	sext.w	a1,s2
    80003162:	8556                	mv	a0,s5
    80003164:	e53ff0ef          	jal	80002fb6 <iget>
    80003168:	74a2                	ld	s1,40(sp)
    8000316a:	7902                	ld	s2,32(sp)
    8000316c:	69e2                	ld	s3,24(sp)
    8000316e:	6a42                	ld	s4,16(sp)
    80003170:	6aa2                	ld	s5,8(sp)
    80003172:	6b02                	ld	s6,0(sp)
    80003174:	b7d9                	j	8000313a <ialloc+0x80>

0000000080003176 <iupdate>:
{
    80003176:	1101                	addi	sp,sp,-32
    80003178:	ec06                	sd	ra,24(sp)
    8000317a:	e822                	sd	s0,16(sp)
    8000317c:	e426                	sd	s1,8(sp)
    8000317e:	e04a                	sd	s2,0(sp)
    80003180:	1000                	addi	s0,sp,32
    80003182:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003184:	415c                	lw	a5,4(a0)
    80003186:	0047d79b          	srliw	a5,a5,0x4
    8000318a:	0001d597          	auipc	a1,0x1d
    8000318e:	69e5a583          	lw	a1,1694(a1) # 80020828 <sb+0x18>
    80003192:	9dbd                	addw	a1,a1,a5
    80003194:	4108                	lw	a0,0(a0)
    80003196:	9c9ff0ef          	jal	80002b5e <bread>
    8000319a:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000319c:	05850793          	addi	a5,a0,88
    800031a0:	40d8                	lw	a4,4(s1)
    800031a2:	8b3d                	andi	a4,a4,15
    800031a4:	071a                	slli	a4,a4,0x6
    800031a6:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800031a8:	04449703          	lh	a4,68(s1)
    800031ac:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800031b0:	04649703          	lh	a4,70(s1)
    800031b4:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800031b8:	04849703          	lh	a4,72(s1)
    800031bc:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800031c0:	04a49703          	lh	a4,74(s1)
    800031c4:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800031c8:	44f8                	lw	a4,76(s1)
    800031ca:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800031cc:	03400613          	li	a2,52
    800031d0:	05048593          	addi	a1,s1,80
    800031d4:	00c78513          	addi	a0,a5,12
    800031d8:	b19fd0ef          	jal	80000cf0 <memmove>
  log_write(bp);
    800031dc:	854a                	mv	a0,s2
    800031de:	43d000ef          	jal	80003e1a <log_write>
  brelse(bp);
    800031e2:	854a                	mv	a0,s2
    800031e4:	a83ff0ef          	jal	80002c66 <brelse>
}
    800031e8:	60e2                	ld	ra,24(sp)
    800031ea:	6442                	ld	s0,16(sp)
    800031ec:	64a2                	ld	s1,8(sp)
    800031ee:	6902                	ld	s2,0(sp)
    800031f0:	6105                	addi	sp,sp,32
    800031f2:	8082                	ret

00000000800031f4 <idup>:
{
    800031f4:	1101                	addi	sp,sp,-32
    800031f6:	ec06                	sd	ra,24(sp)
    800031f8:	e822                	sd	s0,16(sp)
    800031fa:	e426                	sd	s1,8(sp)
    800031fc:	1000                	addi	s0,sp,32
    800031fe:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003200:	0001d517          	auipc	a0,0x1d
    80003204:	63050513          	addi	a0,a0,1584 # 80020830 <itable>
    80003208:	9c9fd0ef          	jal	80000bd0 <acquire>
  ip->ref++;
    8000320c:	449c                	lw	a5,8(s1)
    8000320e:	2785                	addiw	a5,a5,1
    80003210:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003212:	0001d517          	auipc	a0,0x1d
    80003216:	61e50513          	addi	a0,a0,1566 # 80020830 <itable>
    8000321a:	a43fd0ef          	jal	80000c5c <release>
}
    8000321e:	8526                	mv	a0,s1
    80003220:	60e2                	ld	ra,24(sp)
    80003222:	6442                	ld	s0,16(sp)
    80003224:	64a2                	ld	s1,8(sp)
    80003226:	6105                	addi	sp,sp,32
    80003228:	8082                	ret

000000008000322a <ilock>:
{
    8000322a:	1101                	addi	sp,sp,-32
    8000322c:	ec06                	sd	ra,24(sp)
    8000322e:	e822                	sd	s0,16(sp)
    80003230:	e426                	sd	s1,8(sp)
    80003232:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    80003234:	cd19                	beqz	a0,80003252 <ilock+0x28>
    80003236:	84aa                	mv	s1,a0
    80003238:	451c                	lw	a5,8(a0)
    8000323a:	00f05c63          	blez	a5,80003252 <ilock+0x28>
  acquiresleep(&ip->lock);
    8000323e:	0541                	addi	a0,a0,16
    80003240:	543000ef          	jal	80003f82 <acquiresleep>
  if (ip->valid == 0) {
    80003244:	40bc                	lw	a5,64(s1)
    80003246:	cf89                	beqz	a5,80003260 <ilock+0x36>
}
    80003248:	60e2                	ld	ra,24(sp)
    8000324a:	6442                	ld	s0,16(sp)
    8000324c:	64a2                	ld	s1,8(sp)
    8000324e:	6105                	addi	sp,sp,32
    80003250:	8082                	ret
    80003252:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003254:	00004517          	auipc	a0,0x4
    80003258:	21450513          	addi	a0,a0,532 # 80007468 <etext+0x468>
    8000325c:	d94fd0ef          	jal	800007f0 <panic>
    80003260:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003262:	40dc                	lw	a5,4(s1)
    80003264:	0047d79b          	srliw	a5,a5,0x4
    80003268:	0001d597          	auipc	a1,0x1d
    8000326c:	5c05a583          	lw	a1,1472(a1) # 80020828 <sb+0x18>
    80003270:	9dbd                	addw	a1,a1,a5
    80003272:	4088                	lw	a0,0(s1)
    80003274:	8ebff0ef          	jal	80002b5e <bread>
    80003278:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000327a:	05850593          	addi	a1,a0,88
    8000327e:	40dc                	lw	a5,4(s1)
    80003280:	8bbd                	andi	a5,a5,15
    80003282:	079a                	slli	a5,a5,0x6
    80003284:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003286:	00059783          	lh	a5,0(a1)
    8000328a:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000328e:	00259783          	lh	a5,2(a1)
    80003292:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003296:	00459783          	lh	a5,4(a1)
    8000329a:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000329e:	00659783          	lh	a5,6(a1)
    800032a2:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800032a6:	459c                	lw	a5,8(a1)
    800032a8:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800032aa:	03400613          	li	a2,52
    800032ae:	05b1                	addi	a1,a1,12
    800032b0:	05048513          	addi	a0,s1,80
    800032b4:	a3dfd0ef          	jal	80000cf0 <memmove>
    brelse(bp);
    800032b8:	854a                	mv	a0,s2
    800032ba:	9adff0ef          	jal	80002c66 <brelse>
    ip->valid = 1;
    800032be:	4785                	li	a5,1
    800032c0:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    800032c2:	04449783          	lh	a5,68(s1)
    800032c6:	c399                	beqz	a5,800032cc <ilock+0xa2>
    800032c8:	6902                	ld	s2,0(sp)
    800032ca:	bfbd                	j	80003248 <ilock+0x1e>
      panic("ilock: no type");
    800032cc:	00004517          	auipc	a0,0x4
    800032d0:	1a450513          	addi	a0,a0,420 # 80007470 <etext+0x470>
    800032d4:	d1cfd0ef          	jal	800007f0 <panic>

00000000800032d8 <iunlock>:
{
    800032d8:	1101                	addi	sp,sp,-32
    800032da:	ec06                	sd	ra,24(sp)
    800032dc:	e822                	sd	s0,16(sp)
    800032de:	e426                	sd	s1,8(sp)
    800032e0:	e04a                	sd	s2,0(sp)
    800032e2:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800032e4:	c505                	beqz	a0,8000330c <iunlock+0x34>
    800032e6:	84aa                	mv	s1,a0
    800032e8:	01050913          	addi	s2,a0,16
    800032ec:	854a                	mv	a0,s2
    800032ee:	521000ef          	jal	8000400e <holdingsleep>
    800032f2:	cd09                	beqz	a0,8000330c <iunlock+0x34>
    800032f4:	449c                	lw	a5,8(s1)
    800032f6:	00f05b63          	blez	a5,8000330c <iunlock+0x34>
  releasesleep(&ip->lock);
    800032fa:	854a                	mv	a0,s2
    800032fc:	4db000ef          	jal	80003fd6 <releasesleep>
}
    80003300:	60e2                	ld	ra,24(sp)
    80003302:	6442                	ld	s0,16(sp)
    80003304:	64a2                	ld	s1,8(sp)
    80003306:	6902                	ld	s2,0(sp)
    80003308:	6105                	addi	sp,sp,32
    8000330a:	8082                	ret
    panic("iunlock");
    8000330c:	00004517          	auipc	a0,0x4
    80003310:	17450513          	addi	a0,a0,372 # 80007480 <etext+0x480>
    80003314:	cdcfd0ef          	jal	800007f0 <panic>

0000000080003318 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003318:	7179                	addi	sp,sp,-48
    8000331a:	f406                	sd	ra,40(sp)
    8000331c:	f022                	sd	s0,32(sp)
    8000331e:	ec26                	sd	s1,24(sp)
    80003320:	e84a                	sd	s2,16(sp)
    80003322:	e44e                	sd	s3,8(sp)
    80003324:	1800                	addi	s0,sp,48
    80003326:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003328:	05050493          	addi	s1,a0,80
    8000332c:	08050913          	addi	s2,a0,128
    80003330:	a021                	j	80003338 <itrunc+0x20>
    80003332:	0491                	addi	s1,s1,4
    80003334:	01248b63          	beq	s1,s2,8000334a <itrunc+0x32>
    if (ip->addrs[i]) {
    80003338:	408c                	lw	a1,0(s1)
    8000333a:	dde5                	beqz	a1,80003332 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000333c:	0009a503          	lw	a0,0(s3)
    80003340:	a17ff0ef          	jal	80002d56 <bfree>
      ip->addrs[i] = 0;
    80003344:	0004a023          	sw	zero,0(s1)
    80003348:	b7ed                	j	80003332 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    8000334a:	0809a583          	lw	a1,128(s3)
    8000334e:	ed89                	bnez	a1,80003368 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003350:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003354:	854e                	mv	a0,s3
    80003356:	e21ff0ef          	jal	80003176 <iupdate>
}
    8000335a:	70a2                	ld	ra,40(sp)
    8000335c:	7402                	ld	s0,32(sp)
    8000335e:	64e2                	ld	s1,24(sp)
    80003360:	6942                	ld	s2,16(sp)
    80003362:	69a2                	ld	s3,8(sp)
    80003364:	6145                	addi	sp,sp,48
    80003366:	8082                	ret
    80003368:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000336a:	0009a503          	lw	a0,0(s3)
    8000336e:	ff0ff0ef          	jal	80002b5e <bread>
    80003372:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003374:	05850493          	addi	s1,a0,88
    80003378:	45850913          	addi	s2,a0,1112
    8000337c:	a021                	j	80003384 <itrunc+0x6c>
    8000337e:	0491                	addi	s1,s1,4
    80003380:	01248963          	beq	s1,s2,80003392 <itrunc+0x7a>
      if (a[j])
    80003384:	408c                	lw	a1,0(s1)
    80003386:	dde5                	beqz	a1,8000337e <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003388:	0009a503          	lw	a0,0(s3)
    8000338c:	9cbff0ef          	jal	80002d56 <bfree>
    80003390:	b7fd                	j	8000337e <itrunc+0x66>
    brelse(bp);
    80003392:	8552                	mv	a0,s4
    80003394:	8d3ff0ef          	jal	80002c66 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003398:	0809a583          	lw	a1,128(s3)
    8000339c:	0009a503          	lw	a0,0(s3)
    800033a0:	9b7ff0ef          	jal	80002d56 <bfree>
    ip->addrs[NDIRECT] = 0;
    800033a4:	0809a023          	sw	zero,128(s3)
    800033a8:	6a02                	ld	s4,0(sp)
    800033aa:	b75d                	j	80003350 <itrunc+0x38>

00000000800033ac <iput>:
{
    800033ac:	7179                	addi	sp,sp,-48
    800033ae:	f406                	sd	ra,40(sp)
    800033b0:	f022                	sd	s0,32(sp)
    800033b2:	ec26                	sd	s1,24(sp)
    800033b4:	1800                	addi	s0,sp,48
    800033b6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800033b8:	0001d517          	auipc	a0,0x1d
    800033bc:	47850513          	addi	a0,a0,1144 # 80020830 <itable>
    800033c0:	811fd0ef          	jal	80000bd0 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800033c4:	449c                	lw	a5,8(s1)
    800033c6:	4705                	li	a4,1
    800033c8:	00e78f63          	beq	a5,a4,800033e6 <iput+0x3a>
  ip->ref--;
    800033cc:	37fd                	addiw	a5,a5,-1
    800033ce:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800033d0:	0001d517          	auipc	a0,0x1d
    800033d4:	46050513          	addi	a0,a0,1120 # 80020830 <itable>
    800033d8:	885fd0ef          	jal	80000c5c <release>
}
    800033dc:	70a2                	ld	ra,40(sp)
    800033de:	7402                	ld	s0,32(sp)
    800033e0:	64e2                	ld	s1,24(sp)
    800033e2:	6145                	addi	sp,sp,48
    800033e4:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800033e6:	40b8                	lw	a4,64(s1)
    800033e8:	d375                	beqz	a4,800033cc <iput+0x20>
    800033ea:	e84a                	sd	s2,16(sp)
    800033ec:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    800033ee:	0004aa03          	lw	s4,0(s1)
    800033f2:	0044a903          	lw	s2,4(s1)
  if (last) {
    800033f6:	04a49703          	lh	a4,74(s1)
    800033fa:	ef35                	bnez	a4,80003476 <iput+0xca>
    800033fc:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    800033fe:	01048993          	addi	s3,s1,16
    80003402:	854e                	mv	a0,s3
    80003404:	37f000ef          	jal	80003f82 <acquiresleep>
    release(&itable.lock);
    80003408:	0001d517          	auipc	a0,0x1d
    8000340c:	42850513          	addi	a0,a0,1064 # 80020830 <itable>
    80003410:	84dfd0ef          	jal	80000c5c <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003414:	8526                	mv	a0,s1
    80003416:	f03ff0ef          	jal	80003318 <itrunc>
    ip->valid = 0;
    8000341a:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000341e:	854e                	mv	a0,s3
    80003420:	3b7000ef          	jal	80003fd6 <releasesleep>
    acquire(&itable.lock);
    80003424:	0001d517          	auipc	a0,0x1d
    80003428:	40c50513          	addi	a0,a0,1036 # 80020830 <itable>
    8000342c:	fa4fd0ef          	jal	80000bd0 <acquire>
  ip->ref--;
    80003430:	449c                	lw	a5,8(s1)
    80003432:	37fd                	addiw	a5,a5,-1
    80003434:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003436:	0001d517          	auipc	a0,0x1d
    8000343a:	3fa50513          	addi	a0,a0,1018 # 80020830 <itable>
    8000343e:	81ffd0ef          	jal	80000c5c <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003442:	0049559b          	srliw	a1,s2,0x4
    80003446:	0001d797          	auipc	a5,0x1d
    8000344a:	3e27a783          	lw	a5,994(a5) # 80020828 <sb+0x18>
    8000344e:	9dbd                	addw	a1,a1,a5
    80003450:	8552                	mv	a0,s4
    80003452:	f0cff0ef          	jal	80002b5e <bread>
    80003456:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003458:	00f97913          	andi	s2,s2,15
  dip->type = 0;
    8000345c:	091a                	slli	s2,s2,0x6
    8000345e:	992a                	add	s2,s2,a0
    80003460:	04091c23          	sh	zero,88(s2)
  log_write(bp);
    80003464:	1b7000ef          	jal	80003e1a <log_write>
  brelse(bp);
    80003468:	8526                	mv	a0,s1
    8000346a:	ffcff0ef          	jal	80002c66 <brelse>
}
    8000346e:	6942                	ld	s2,16(sp)
    80003470:	69a2                	ld	s3,8(sp)
    80003472:	6a02                	ld	s4,0(sp)
    80003474:	b7a5                	j	800033dc <iput+0x30>
    80003476:	6942                	ld	s2,16(sp)
    80003478:	6a02                	ld	s4,0(sp)
    8000347a:	bf89                	j	800033cc <iput+0x20>

000000008000347c <iunlockput>:
{
    8000347c:	1101                	addi	sp,sp,-32
    8000347e:	ec06                	sd	ra,24(sp)
    80003480:	e822                	sd	s0,16(sp)
    80003482:	e426                	sd	s1,8(sp)
    80003484:	1000                	addi	s0,sp,32
    80003486:	84aa                	mv	s1,a0
  iunlock(ip);
    80003488:	e51ff0ef          	jal	800032d8 <iunlock>
  iput(ip);
    8000348c:	8526                	mv	a0,s1
    8000348e:	f1fff0ef          	jal	800033ac <iput>
}
    80003492:	60e2                	ld	ra,24(sp)
    80003494:	6442                	ld	s0,16(sp)
    80003496:	64a2                	ld	s1,8(sp)
    80003498:	6105                	addi	sp,sp,32
    8000349a:	8082                	ret

000000008000349c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000349c:	0001d717          	auipc	a4,0x1d
    800034a0:	38072703          	lw	a4,896(a4) # 8002081c <sb+0xc>
    800034a4:	4785                	li	a5,1
    800034a6:	0ae7ff63          	bgeu	a5,a4,80003564 <ireclaim+0xc8>
{
    800034aa:	7139                	addi	sp,sp,-64
    800034ac:	fc06                	sd	ra,56(sp)
    800034ae:	f822                	sd	s0,48(sp)
    800034b0:	f426                	sd	s1,40(sp)
    800034b2:	f04a                	sd	s2,32(sp)
    800034b4:	ec4e                	sd	s3,24(sp)
    800034b6:	e852                	sd	s4,16(sp)
    800034b8:	e456                	sd	s5,8(sp)
    800034ba:	e05a                	sd	s6,0(sp)
    800034bc:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800034be:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800034c0:	00050a1b          	sext.w	s4,a0
    800034c4:	0001da97          	auipc	s5,0x1d
    800034c8:	34ca8a93          	addi	s5,s5,844 # 80020810 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    800034cc:	00004b17          	auipc	s6,0x4
    800034d0:	fbcb0b13          	addi	s6,s6,-68 # 80007488 <etext+0x488>
    800034d4:	a099                	j	8000351a <ireclaim+0x7e>
    800034d6:	85ce                	mv	a1,s3
    800034d8:	855a                	mv	a0,s6
    800034da:	830fd0ef          	jal	8000050a <printk>
      ip = iget(dev, inum);
    800034de:	85ce                	mv	a1,s3
    800034e0:	8552                	mv	a0,s4
    800034e2:	ad5ff0ef          	jal	80002fb6 <iget>
    800034e6:	89aa                	mv	s3,a0
    brelse(bp);
    800034e8:	854a                	mv	a0,s2
    800034ea:	f7cff0ef          	jal	80002c66 <brelse>
    if (ip) {
    800034ee:	00098f63          	beqz	s3,8000350c <ireclaim+0x70>
      begin_op();
    800034f2:	782000ef          	jal	80003c74 <begin_op>
      ilock(ip);
    800034f6:	854e                	mv	a0,s3
    800034f8:	d33ff0ef          	jal	8000322a <ilock>
      iunlock(ip);
    800034fc:	854e                	mv	a0,s3
    800034fe:	ddbff0ef          	jal	800032d8 <iunlock>
      iput(ip);
    80003502:	854e                	mv	a0,s3
    80003504:	ea9ff0ef          	jal	800033ac <iput>
      end_op();
    80003508:	7f2000ef          	jal	80003cfa <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000350c:	0485                	addi	s1,s1,1
    8000350e:	00caa703          	lw	a4,12(s5)
    80003512:	0004879b          	sext.w	a5,s1
    80003516:	02e7fd63          	bgeu	a5,a4,80003550 <ireclaim+0xb4>
    8000351a:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000351e:	0044d593          	srli	a1,s1,0x4
    80003522:	018aa783          	lw	a5,24(s5)
    80003526:	9dbd                	addw	a1,a1,a5
    80003528:	8552                	mv	a0,s4
    8000352a:	e34ff0ef          	jal	80002b5e <bread>
    8000352e:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003530:	05850793          	addi	a5,a0,88
    80003534:	00f9f713          	andi	a4,s3,15
    80003538:	071a                	slli	a4,a4,0x6
    8000353a:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    8000353c:	00079703          	lh	a4,0(a5)
    80003540:	c701                	beqz	a4,80003548 <ireclaim+0xac>
    80003542:	00679783          	lh	a5,6(a5)
    80003546:	dbc1                	beqz	a5,800034d6 <ireclaim+0x3a>
    brelse(bp);
    80003548:	854a                	mv	a0,s2
    8000354a:	f1cff0ef          	jal	80002c66 <brelse>
    if (ip) {
    8000354e:	bf7d                	j	8000350c <ireclaim+0x70>
}
    80003550:	70e2                	ld	ra,56(sp)
    80003552:	7442                	ld	s0,48(sp)
    80003554:	74a2                	ld	s1,40(sp)
    80003556:	7902                	ld	s2,32(sp)
    80003558:	69e2                	ld	s3,24(sp)
    8000355a:	6a42                	ld	s4,16(sp)
    8000355c:	6aa2                	ld	s5,8(sp)
    8000355e:	6b02                	ld	s6,0(sp)
    80003560:	6121                	addi	sp,sp,64
    80003562:	8082                	ret
    80003564:	8082                	ret

0000000080003566 <fsinit>:
{
    80003566:	7179                	addi	sp,sp,-48
    80003568:	f406                	sd	ra,40(sp)
    8000356a:	f022                	sd	s0,32(sp)
    8000356c:	ec26                	sd	s1,24(sp)
    8000356e:	e84a                	sd	s2,16(sp)
    80003570:	e44e                	sd	s3,8(sp)
    80003572:	1800                	addi	s0,sp,48
    80003574:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    80003576:	4585                	li	a1,1
    80003578:	de6ff0ef          	jal	80002b5e <bread>
    8000357c:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000357e:	0001d997          	auipc	s3,0x1d
    80003582:	29298993          	addi	s3,s3,658 # 80020810 <sb>
    80003586:	02000613          	li	a2,32
    8000358a:	05850593          	addi	a1,a0,88
    8000358e:	854e                	mv	a0,s3
    80003590:	f60fd0ef          	jal	80000cf0 <memmove>
  brelse(bp);
    80003594:	854a                	mv	a0,s2
    80003596:	ed0ff0ef          	jal	80002c66 <brelse>
  if (sb.magic != FSMAGIC)
    8000359a:	0009a703          	lw	a4,0(s3)
    8000359e:	102037b7          	lui	a5,0x10203
    800035a2:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800035a6:	02f71363          	bne	a4,a5,800035cc <fsinit+0x66>
  initlog(dev, &sb);
    800035aa:	0001d597          	auipc	a1,0x1d
    800035ae:	26658593          	addi	a1,a1,614 # 80020810 <sb>
    800035b2:	8526                	mv	a0,s1
    800035b4:	642000ef          	jal	80003bf6 <initlog>
  ireclaim(dev);
    800035b8:	8526                	mv	a0,s1
    800035ba:	ee3ff0ef          	jal	8000349c <ireclaim>
}
    800035be:	70a2                	ld	ra,40(sp)
    800035c0:	7402                	ld	s0,32(sp)
    800035c2:	64e2                	ld	s1,24(sp)
    800035c4:	6942                	ld	s2,16(sp)
    800035c6:	69a2                	ld	s3,8(sp)
    800035c8:	6145                	addi	sp,sp,48
    800035ca:	8082                	ret
    panic("invalid file system");
    800035cc:	00004517          	auipc	a0,0x4
    800035d0:	edc50513          	addi	a0,a0,-292 # 800074a8 <etext+0x4a8>
    800035d4:	a1cfd0ef          	jal	800007f0 <panic>

00000000800035d8 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800035d8:	1141                	addi	sp,sp,-16
    800035da:	e422                	sd	s0,8(sp)
    800035dc:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800035de:	411c                	lw	a5,0(a0)
    800035e0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800035e2:	415c                	lw	a5,4(a0)
    800035e4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800035e6:	04451783          	lh	a5,68(a0)
    800035ea:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800035ee:	04a51783          	lh	a5,74(a0)
    800035f2:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800035f6:	04c56783          	lwu	a5,76(a0)
    800035fa:	e99c                	sd	a5,16(a1)
}
    800035fc:	6422                	ld	s0,8(sp)
    800035fe:	0141                	addi	sp,sp,16
    80003600:	8082                	ret

0000000080003602 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003602:	457c                	lw	a5,76(a0)
    80003604:	0ed7eb63          	bltu	a5,a3,800036fa <readi+0xf8>
{
    80003608:	7159                	addi	sp,sp,-112
    8000360a:	f486                	sd	ra,104(sp)
    8000360c:	f0a2                	sd	s0,96(sp)
    8000360e:	eca6                	sd	s1,88(sp)
    80003610:	e0d2                	sd	s4,64(sp)
    80003612:	fc56                	sd	s5,56(sp)
    80003614:	f85a                	sd	s6,48(sp)
    80003616:	f45e                	sd	s7,40(sp)
    80003618:	1880                	addi	s0,sp,112
    8000361a:	8b2a                	mv	s6,a0
    8000361c:	8bae                	mv	s7,a1
    8000361e:	8a32                	mv	s4,a2
    80003620:	84b6                	mv	s1,a3
    80003622:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003624:	9f35                	addw	a4,a4,a3
    return 0;
    80003626:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003628:	0cd76063          	bltu	a4,a3,800036e8 <readi+0xe6>
    8000362c:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    8000362e:	00e7f463          	bgeu	a5,a4,80003636 <readi+0x34>
    n = ip->size - off;
    80003632:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003636:	080a8f63          	beqz	s5,800036d4 <readi+0xd2>
    8000363a:	e8ca                	sd	s2,80(sp)
    8000363c:	f062                	sd	s8,32(sp)
    8000363e:	ec66                	sd	s9,24(sp)
    80003640:	e86a                	sd	s10,16(sp)
    80003642:	e46e                	sd	s11,8(sp)
    80003644:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003646:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    8000364a:	5c7d                	li	s8,-1
    8000364c:	a80d                	j	8000367e <readi+0x7c>
    8000364e:	020d1d93          	slli	s11,s10,0x20
    80003652:	020ddd93          	srli	s11,s11,0x20
    80003656:	05890613          	addi	a2,s2,88
    8000365a:	86ee                	mv	a3,s11
    8000365c:	963a                	add	a2,a2,a4
    8000365e:	85d2                	mv	a1,s4
    80003660:	855e                	mv	a0,s7
    80003662:	c33fe0ef          	jal	80002294 <either_copyout>
    80003666:	05850763          	beq	a0,s8,800036b4 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000366a:	854a                	mv	a0,s2
    8000366c:	dfaff0ef          	jal	80002c66 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003670:	013d09bb          	addw	s3,s10,s3
    80003674:	009d04bb          	addw	s1,s10,s1
    80003678:	9a6e                	add	s4,s4,s11
    8000367a:	0559f763          	bgeu	s3,s5,800036c8 <readi+0xc6>
    uint addr = bmap(ip, off / BSIZE);
    8000367e:	00a4d59b          	srliw	a1,s1,0xa
    80003682:	855a                	mv	a0,s6
    80003684:	85fff0ef          	jal	80002ee2 <bmap>
    80003688:	0005059b          	sext.w	a1,a0
    if (addr == 0)
    8000368c:	c5b1                	beqz	a1,800036d8 <readi+0xd6>
    bp = bread(ip->dev, addr);
    8000368e:	000b2503          	lw	a0,0(s6)
    80003692:	cccff0ef          	jal	80002b5e <bread>
    80003696:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003698:	3ff4f713          	andi	a4,s1,1023
    8000369c:	40ec87bb          	subw	a5,s9,a4
    800036a0:	413a86bb          	subw	a3,s5,s3
    800036a4:	8d3e                	mv	s10,a5
    800036a6:	2781                	sext.w	a5,a5
    800036a8:	0006861b          	sext.w	a2,a3
    800036ac:	faf671e3          	bgeu	a2,a5,8000364e <readi+0x4c>
    800036b0:	8d36                	mv	s10,a3
    800036b2:	bf71                	j	8000364e <readi+0x4c>
      brelse(bp);
    800036b4:	854a                	mv	a0,s2
    800036b6:	db0ff0ef          	jal	80002c66 <brelse>
      tot = -1;
    800036ba:	59fd                	li	s3,-1
      break;
    800036bc:	6946                	ld	s2,80(sp)
    800036be:	7c02                	ld	s8,32(sp)
    800036c0:	6ce2                	ld	s9,24(sp)
    800036c2:	6d42                	ld	s10,16(sp)
    800036c4:	6da2                	ld	s11,8(sp)
    800036c6:	a831                	j	800036e2 <readi+0xe0>
    800036c8:	6946                	ld	s2,80(sp)
    800036ca:	7c02                	ld	s8,32(sp)
    800036cc:	6ce2                	ld	s9,24(sp)
    800036ce:	6d42                	ld	s10,16(sp)
    800036d0:	6da2                	ld	s11,8(sp)
    800036d2:	a801                	j	800036e2 <readi+0xe0>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800036d4:	89d6                	mv	s3,s5
    800036d6:	a031                	j	800036e2 <readi+0xe0>
    800036d8:	6946                	ld	s2,80(sp)
    800036da:	7c02                	ld	s8,32(sp)
    800036dc:	6ce2                	ld	s9,24(sp)
    800036de:	6d42                	ld	s10,16(sp)
    800036e0:	6da2                	ld	s11,8(sp)
  }
  return tot;
    800036e2:	0009851b          	sext.w	a0,s3
    800036e6:	69a6                	ld	s3,72(sp)
}
    800036e8:	70a6                	ld	ra,104(sp)
    800036ea:	7406                	ld	s0,96(sp)
    800036ec:	64e6                	ld	s1,88(sp)
    800036ee:	6a06                	ld	s4,64(sp)
    800036f0:	7ae2                	ld	s5,56(sp)
    800036f2:	7b42                	ld	s6,48(sp)
    800036f4:	7ba2                	ld	s7,40(sp)
    800036f6:	6165                	addi	sp,sp,112
    800036f8:	8082                	ret
    return 0;
    800036fa:	4501                	li	a0,0
}
    800036fc:	8082                	ret

00000000800036fe <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    800036fe:	457c                	lw	a5,76(a0)
    80003700:	10d7e363          	bltu	a5,a3,80003806 <writei+0x108>
{
    80003704:	7159                	addi	sp,sp,-112
    80003706:	f486                	sd	ra,104(sp)
    80003708:	f0a2                	sd	s0,96(sp)
    8000370a:	e8ca                	sd	s2,80(sp)
    8000370c:	e0d2                	sd	s4,64(sp)
    8000370e:	fc56                	sd	s5,56(sp)
    80003710:	f85a                	sd	s6,48(sp)
    80003712:	f45e                	sd	s7,40(sp)
    80003714:	1880                	addi	s0,sp,112
    80003716:	8aaa                	mv	s5,a0
    80003718:	8bae                	mv	s7,a1
    8000371a:	8a32                	mv	s4,a2
    8000371c:	8936                	mv	s2,a3
    8000371e:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003720:	00e687bb          	addw	a5,a3,a4
    80003724:	0ed7e363          	bltu	a5,a3,8000380a <writei+0x10c>
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003728:	00043737          	lui	a4,0x43
    8000372c:	0ef76163          	bltu	a4,a5,8000380e <writei+0x110>
    80003730:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003732:	0c0b0263          	beqz	s6,800037f6 <writei+0xf8>
    80003736:	eca6                	sd	s1,88(sp)
    80003738:	f062                	sd	s8,32(sp)
    8000373a:	ec66                	sd	s9,24(sp)
    8000373c:	e86a                	sd	s10,16(sp)
    8000373e:	e46e                	sd	s11,8(sp)
    80003740:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003742:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003746:	5c7d                	li	s8,-1
    80003748:	a825                	j	80003780 <writei+0x82>
    8000374a:	020d1d93          	slli	s11,s10,0x20
    8000374e:	020ddd93          	srli	s11,s11,0x20
    80003752:	05848513          	addi	a0,s1,88
    80003756:	86ee                	mv	a3,s11
    80003758:	8652                	mv	a2,s4
    8000375a:	85de                	mv	a1,s7
    8000375c:	953a                	add	a0,a0,a4
    8000375e:	b83fe0ef          	jal	800022e0 <either_copyin>
    80003762:	05850a63          	beq	a0,s8,800037b6 <writei+0xb8>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003766:	8526                	mv	a0,s1
    80003768:	6b2000ef          	jal	80003e1a <log_write>
    brelse(bp);
    8000376c:	8526                	mv	a0,s1
    8000376e:	cf8ff0ef          	jal	80002c66 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003772:	013d09bb          	addw	s3,s10,s3
    80003776:	012d093b          	addw	s2,s10,s2
    8000377a:	9a6e                	add	s4,s4,s11
    8000377c:	0569f363          	bgeu	s3,s6,800037c2 <writei+0xc4>
    uint addr = bmap(ip, off / BSIZE);
    80003780:	00a9559b          	srliw	a1,s2,0xa
    80003784:	8556                	mv	a0,s5
    80003786:	f5cff0ef          	jal	80002ee2 <bmap>
    8000378a:	0005059b          	sext.w	a1,a0
    if (addr == 0)
    8000378e:	c995                	beqz	a1,800037c2 <writei+0xc4>
    bp = bread(ip->dev, addr);
    80003790:	000aa503          	lw	a0,0(s5)
    80003794:	bcaff0ef          	jal	80002b5e <bread>
    80003798:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    8000379a:	3ff97713          	andi	a4,s2,1023
    8000379e:	40ec87bb          	subw	a5,s9,a4
    800037a2:	413b06bb          	subw	a3,s6,s3
    800037a6:	8d3e                	mv	s10,a5
    800037a8:	2781                	sext.w	a5,a5
    800037aa:	0006861b          	sext.w	a2,a3
    800037ae:	f8f67ee3          	bgeu	a2,a5,8000374a <writei+0x4c>
    800037b2:	8d36                	mv	s10,a3
    800037b4:	bf59                	j	8000374a <writei+0x4c>
      log_write(bp);
    800037b6:	8526                	mv	a0,s1
    800037b8:	662000ef          	jal	80003e1a <log_write>
      brelse(bp);
    800037bc:	8526                	mv	a0,s1
    800037be:	ca8ff0ef          	jal	80002c66 <brelse>
  }

  if (off > ip->size)
    800037c2:	04caa783          	lw	a5,76(s5)
    800037c6:	0327fa63          	bgeu	a5,s2,800037fa <writei+0xfc>
    ip->size = off;
    800037ca:	052aa623          	sw	s2,76(s5)
    800037ce:	64e6                	ld	s1,88(sp)
    800037d0:	7c02                	ld	s8,32(sp)
    800037d2:	6ce2                	ld	s9,24(sp)
    800037d4:	6d42                	ld	s10,16(sp)
    800037d6:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    800037d8:	8556                	mv	a0,s5
    800037da:	99dff0ef          	jal	80003176 <iupdate>

  return tot;
    800037de:	0009851b          	sext.w	a0,s3
    800037e2:	69a6                	ld	s3,72(sp)
}
    800037e4:	70a6                	ld	ra,104(sp)
    800037e6:	7406                	ld	s0,96(sp)
    800037e8:	6946                	ld	s2,80(sp)
    800037ea:	6a06                	ld	s4,64(sp)
    800037ec:	7ae2                	ld	s5,56(sp)
    800037ee:	7b42                	ld	s6,48(sp)
    800037f0:	7ba2                	ld	s7,40(sp)
    800037f2:	6165                	addi	sp,sp,112
    800037f4:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    800037f6:	89da                	mv	s3,s6
    800037f8:	b7c5                	j	800037d8 <writei+0xda>
    800037fa:	64e6                	ld	s1,88(sp)
    800037fc:	7c02                	ld	s8,32(sp)
    800037fe:	6ce2                	ld	s9,24(sp)
    80003800:	6d42                	ld	s10,16(sp)
    80003802:	6da2                	ld	s11,8(sp)
    80003804:	bfd1                	j	800037d8 <writei+0xda>
    return -1;
    80003806:	557d                	li	a0,-1
}
    80003808:	8082                	ret
    return -1;
    8000380a:	557d                	li	a0,-1
    8000380c:	bfe1                	j	800037e4 <writei+0xe6>
    return -1;
    8000380e:	557d                	li	a0,-1
    80003810:	bfd1                	j	800037e4 <writei+0xe6>

0000000080003812 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003812:	1141                	addi	sp,sp,-16
    80003814:	e406                	sd	ra,8(sp)
    80003816:	e022                	sd	s0,0(sp)
    80003818:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000381a:	4639                	li	a2,14
    8000381c:	d44fd0ef          	jal	80000d60 <strncmp>
}
    80003820:	60a2                	ld	ra,8(sp)
    80003822:	6402                	ld	s0,0(sp)
    80003824:	0141                	addi	sp,sp,16
    80003826:	8082                	ret

0000000080003828 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003828:	7139                	addi	sp,sp,-64
    8000382a:	fc06                	sd	ra,56(sp)
    8000382c:	f822                	sd	s0,48(sp)
    8000382e:	f426                	sd	s1,40(sp)
    80003830:	f04a                	sd	s2,32(sp)
    80003832:	ec4e                	sd	s3,24(sp)
    80003834:	e852                	sd	s4,16(sp)
    80003836:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003838:	04451703          	lh	a4,68(a0)
    8000383c:	4785                	li	a5,1
    8000383e:	00f71a63          	bne	a4,a5,80003852 <dirlookup+0x2a>
    80003842:	892a                	mv	s2,a0
    80003844:	89ae                	mv	s3,a1
    80003846:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003848:	457c                	lw	a5,76(a0)
    8000384a:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    8000384c:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000384e:	e39d                	bnez	a5,80003874 <dirlookup+0x4c>
    80003850:	a095                	j	800038b4 <dirlookup+0x8c>
    panic("dirlookup not DIR");
    80003852:	00004517          	auipc	a0,0x4
    80003856:	c6e50513          	addi	a0,a0,-914 # 800074c0 <etext+0x4c0>
    8000385a:	f97fc0ef          	jal	800007f0 <panic>
      panic("dirlookup read");
    8000385e:	00004517          	auipc	a0,0x4
    80003862:	c7a50513          	addi	a0,a0,-902 # 800074d8 <etext+0x4d8>
    80003866:	f8bfc0ef          	jal	800007f0 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000386a:	24c1                	addiw	s1,s1,16
    8000386c:	04c92783          	lw	a5,76(s2)
    80003870:	04f4f163          	bgeu	s1,a5,800038b2 <dirlookup+0x8a>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003874:	4741                	li	a4,16
    80003876:	86a6                	mv	a3,s1
    80003878:	fc040613          	addi	a2,s0,-64
    8000387c:	4581                	li	a1,0
    8000387e:	854a                	mv	a0,s2
    80003880:	d83ff0ef          	jal	80003602 <readi>
    80003884:	47c1                	li	a5,16
    80003886:	fcf51ce3          	bne	a0,a5,8000385e <dirlookup+0x36>
    if (de.inum == 0)
    8000388a:	fc045783          	lhu	a5,-64(s0)
    8000388e:	dff1                	beqz	a5,8000386a <dirlookup+0x42>
    if (namecmp(name, de.name) == 0) {
    80003890:	fc240593          	addi	a1,s0,-62
    80003894:	854e                	mv	a0,s3
    80003896:	f7dff0ef          	jal	80003812 <namecmp>
    8000389a:	f961                	bnez	a0,8000386a <dirlookup+0x42>
      if (poff)
    8000389c:	000a0463          	beqz	s4,800038a4 <dirlookup+0x7c>
        *poff = off;
    800038a0:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800038a4:	fc045583          	lhu	a1,-64(s0)
    800038a8:	00092503          	lw	a0,0(s2)
    800038ac:	f0aff0ef          	jal	80002fb6 <iget>
    800038b0:	a011                	j	800038b4 <dirlookup+0x8c>
  return 0;
    800038b2:	4501                	li	a0,0
}
    800038b4:	70e2                	ld	ra,56(sp)
    800038b6:	7442                	ld	s0,48(sp)
    800038b8:	74a2                	ld	s1,40(sp)
    800038ba:	7902                	ld	s2,32(sp)
    800038bc:	69e2                	ld	s3,24(sp)
    800038be:	6a42                	ld	s4,16(sp)
    800038c0:	6121                	addi	sp,sp,64
    800038c2:	8082                	ret

00000000800038c4 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    800038c4:	711d                	addi	sp,sp,-96
    800038c6:	ec86                	sd	ra,88(sp)
    800038c8:	e8a2                	sd	s0,80(sp)
    800038ca:	e4a6                	sd	s1,72(sp)
    800038cc:	e0ca                	sd	s2,64(sp)
    800038ce:	fc4e                	sd	s3,56(sp)
    800038d0:	f852                	sd	s4,48(sp)
    800038d2:	f456                	sd	s5,40(sp)
    800038d4:	f05a                	sd	s6,32(sp)
    800038d6:	ec5e                	sd	s7,24(sp)
    800038d8:	e862                	sd	s8,16(sp)
    800038da:	e466                	sd	s9,8(sp)
    800038dc:	1080                	addi	s0,sp,96
    800038de:	84aa                	mv	s1,a0
    800038e0:	8b2e                	mv	s6,a1
    800038e2:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    800038e4:	00054703          	lbu	a4,0(a0)
    800038e8:	02f00793          	li	a5,47
    800038ec:	00f70e63          	beq	a4,a5,80003908 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    800038f0:	ff3fd0ef          	jal	800018e2 <myproc>
    800038f4:	15053503          	ld	a0,336(a0)
    800038f8:	8fdff0ef          	jal	800031f4 <idup>
    800038fc:	8a2a                	mv	s4,a0
  while (*path == '/')
    800038fe:	02f00913          	li	s2,47
  if (len >= DIRSIZ)
    80003902:	4c35                	li	s8,13

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003904:	4b85                	li	s7,1
    80003906:	a075                	j	800039b2 <namex+0xee>
    ip = iget(ROOTDEV, ROOTINO);
    80003908:	4585                	li	a1,1
    8000390a:	4505                	li	a0,1
    8000390c:	eaaff0ef          	jal	80002fb6 <iget>
    80003910:	8a2a                	mv	s4,a0
    80003912:	b7f5                	j	800038fe <namex+0x3a>
      iunlockput(ip);
    80003914:	8552                	mv	a0,s4
    80003916:	b67ff0ef          	jal	8000347c <iunlockput>
      return 0;
    8000391a:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    8000391c:	8552                	mv	a0,s4
    8000391e:	60e6                	ld	ra,88(sp)
    80003920:	6446                	ld	s0,80(sp)
    80003922:	64a6                	ld	s1,72(sp)
    80003924:	6906                	ld	s2,64(sp)
    80003926:	79e2                	ld	s3,56(sp)
    80003928:	7a42                	ld	s4,48(sp)
    8000392a:	7aa2                	ld	s5,40(sp)
    8000392c:	7b02                	ld	s6,32(sp)
    8000392e:	6be2                	ld	s7,24(sp)
    80003930:	6c42                	ld	s8,16(sp)
    80003932:	6ca2                	ld	s9,8(sp)
    80003934:	6125                	addi	sp,sp,96
    80003936:	8082                	ret
      iunlockput(ip);
    80003938:	8552                	mv	a0,s4
    8000393a:	b43ff0ef          	jal	8000347c <iunlockput>
      return 0;
    8000393e:	4a01                	li	s4,0
    80003940:	bff1                	j	8000391c <namex+0x58>
      iunlock(ip);
    80003942:	8552                	mv	a0,s4
    80003944:	995ff0ef          	jal	800032d8 <iunlock>
      return ip;
    80003948:	bfd1                	j	8000391c <namex+0x58>
      iunlockput(ip);
    8000394a:	8552                	mv	a0,s4
    8000394c:	b31ff0ef          	jal	8000347c <iunlockput>
      return 0;
    80003950:	8a4e                	mv	s4,s3
    80003952:	b7e9                	j	8000391c <namex+0x58>
  len = path - s;
    80003954:	40998633          	sub	a2,s3,s1
    80003958:	00060c9b          	sext.w	s9,a2
  if (len >= DIRSIZ)
    8000395c:	099c5363          	bge	s8,s9,800039e2 <namex+0x11e>
    memmove(name, s, DIRSIZ);
    80003960:	4639                	li	a2,14
    80003962:	85a6                	mv	a1,s1
    80003964:	8556                	mv	a0,s5
    80003966:	b8afd0ef          	jal	80000cf0 <memmove>
    8000396a:	84ce                	mv	s1,s3
  while (*path == '/')
    8000396c:	0004c783          	lbu	a5,0(s1)
    80003970:	09279363          	bne	a5,s2,800039f6 <namex+0x132>
    path++;
    80003974:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003976:	0004c783          	lbu	a5,0(s1)
    8000397a:	ff278de3          	beq	a5,s2,80003974 <namex+0xb0>
    ilock(ip);
    8000397e:	8552                	mv	a0,s4
    80003980:	8abff0ef          	jal	8000322a <ilock>
    if (ip->type != T_DIR) {
    80003984:	044a1783          	lh	a5,68(s4)
    80003988:	f97796e3          	bne	a5,s7,80003914 <namex+0x50>
    if (ip->nlink == 0) {
    8000398c:	04aa1783          	lh	a5,74(s4)
    80003990:	d7c5                	beqz	a5,80003938 <namex+0x74>
    if (nameiparent && *path == '\0') {
    80003992:	000b0563          	beqz	s6,8000399c <namex+0xd8>
    80003996:	0004c783          	lbu	a5,0(s1)
    8000399a:	d7c5                	beqz	a5,80003942 <namex+0x7e>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    8000399c:	4601                	li	a2,0
    8000399e:	85d6                	mv	a1,s5
    800039a0:	8552                	mv	a0,s4
    800039a2:	e87ff0ef          	jal	80003828 <dirlookup>
    800039a6:	89aa                	mv	s3,a0
    800039a8:	d14d                	beqz	a0,8000394a <namex+0x86>
    iunlockput(ip);
    800039aa:	8552                	mv	a0,s4
    800039ac:	ad1ff0ef          	jal	8000347c <iunlockput>
    ip = next;
    800039b0:	8a4e                	mv	s4,s3
  while (*path == '/')
    800039b2:	0004c783          	lbu	a5,0(s1)
    800039b6:	01279763          	bne	a5,s2,800039c4 <namex+0x100>
    path++;
    800039ba:	0485                	addi	s1,s1,1
  while (*path == '/')
    800039bc:	0004c783          	lbu	a5,0(s1)
    800039c0:	ff278de3          	beq	a5,s2,800039ba <namex+0xf6>
  if (*path == 0)
    800039c4:	cb95                	beqz	a5,800039f8 <namex+0x134>
  while (*path != '/' && *path != 0)
    800039c6:	0004c783          	lbu	a5,0(s1)
    800039ca:	89a6                	mv	s3,s1
  len = path - s;
    800039cc:	4c81                	li	s9,0
    800039ce:	4601                	li	a2,0
  while (*path != '/' && *path != 0)
    800039d0:	01278963          	beq	a5,s2,800039e2 <namex+0x11e>
    800039d4:	d3c1                	beqz	a5,80003954 <namex+0x90>
    path++;
    800039d6:	0985                	addi	s3,s3,1
  while (*path != '/' && *path != 0)
    800039d8:	0009c783          	lbu	a5,0(s3)
    800039dc:	ff279ce3          	bne	a5,s2,800039d4 <namex+0x110>
    800039e0:	bf95                	j	80003954 <namex+0x90>
    memmove(name, s, len);
    800039e2:	2601                	sext.w	a2,a2
    800039e4:	85a6                	mv	a1,s1
    800039e6:	8556                	mv	a0,s5
    800039e8:	b08fd0ef          	jal	80000cf0 <memmove>
    name[len] = 0;
    800039ec:	9cd6                	add	s9,s9,s5
    800039ee:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    800039f2:	84ce                	mv	s1,s3
    800039f4:	bfa5                	j	8000396c <namex+0xa8>
  while ((path = skipelem(path, name)) != 0) {
    800039f6:	f4c1                	bnez	s1,8000397e <namex+0xba>
  if (nameiparent) {
    800039f8:	f20b02e3          	beqz	s6,8000391c <namex+0x58>
    iput(ip);
    800039fc:	8552                	mv	a0,s4
    800039fe:	9afff0ef          	jal	800033ac <iput>
    return 0;
    80003a02:	4a01                	li	s4,0
    80003a04:	bf21                	j	8000391c <namex+0x58>

0000000080003a06 <dirlink>:
{
    80003a06:	7139                	addi	sp,sp,-64
    80003a08:	fc06                	sd	ra,56(sp)
    80003a0a:	f822                	sd	s0,48(sp)
    80003a0c:	f04a                	sd	s2,32(sp)
    80003a0e:	ec4e                	sd	s3,24(sp)
    80003a10:	e852                	sd	s4,16(sp)
    80003a12:	0080                	addi	s0,sp,64
    80003a14:	892a                	mv	s2,a0
    80003a16:	8a2e                	mv	s4,a1
    80003a18:	89b2                	mv	s3,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003a1a:	4601                	li	a2,0
    80003a1c:	e0dff0ef          	jal	80003828 <dirlookup>
    80003a20:	e535                	bnez	a0,80003a8c <dirlink+0x86>
    80003a22:	f426                	sd	s1,40(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003a24:	04c92483          	lw	s1,76(s2)
    80003a28:	c48d                	beqz	s1,80003a52 <dirlink+0x4c>
    80003a2a:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003a2c:	4741                	li	a4,16
    80003a2e:	86a6                	mv	a3,s1
    80003a30:	fc040613          	addi	a2,s0,-64
    80003a34:	4581                	li	a1,0
    80003a36:	854a                	mv	a0,s2
    80003a38:	bcbff0ef          	jal	80003602 <readi>
    80003a3c:	47c1                	li	a5,16
    80003a3e:	04f51b63          	bne	a0,a5,80003a94 <dirlink+0x8e>
    if (de.inum == 0)
    80003a42:	fc045783          	lhu	a5,-64(s0)
    80003a46:	c791                	beqz	a5,80003a52 <dirlink+0x4c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003a48:	24c1                	addiw	s1,s1,16
    80003a4a:	04c92783          	lw	a5,76(s2)
    80003a4e:	fcf4efe3          	bltu	s1,a5,80003a2c <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003a52:	4639                	li	a2,14
    80003a54:	85d2                	mv	a1,s4
    80003a56:	fc240513          	addi	a0,s0,-62
    80003a5a:	b3cfd0ef          	jal	80000d96 <strncpy>
  de.inum = inum;
    80003a5e:	fd341023          	sh	s3,-64(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003a62:	4741                	li	a4,16
    80003a64:	86a6                	mv	a3,s1
    80003a66:	fc040613          	addi	a2,s0,-64
    80003a6a:	4581                	li	a1,0
    80003a6c:	854a                	mv	a0,s2
    80003a6e:	c91ff0ef          	jal	800036fe <writei>
    80003a72:	1541                	addi	a0,a0,-16
    80003a74:	00a03533          	snez	a0,a0
    80003a78:	40a00533          	neg	a0,a0
    80003a7c:	74a2                	ld	s1,40(sp)
}
    80003a7e:	70e2                	ld	ra,56(sp)
    80003a80:	7442                	ld	s0,48(sp)
    80003a82:	7902                	ld	s2,32(sp)
    80003a84:	69e2                	ld	s3,24(sp)
    80003a86:	6a42                	ld	s4,16(sp)
    80003a88:	6121                	addi	sp,sp,64
    80003a8a:	8082                	ret
    iput(ip);
    80003a8c:	921ff0ef          	jal	800033ac <iput>
    return -1;
    80003a90:	557d                	li	a0,-1
    80003a92:	b7f5                	j	80003a7e <dirlink+0x78>
      panic("dirlink read");
    80003a94:	00004517          	auipc	a0,0x4
    80003a98:	a5450513          	addi	a0,a0,-1452 # 800074e8 <etext+0x4e8>
    80003a9c:	d55fc0ef          	jal	800007f0 <panic>

0000000080003aa0 <namei>:

struct inode *
namei(char *path)
{
    80003aa0:	1101                	addi	sp,sp,-32
    80003aa2:	ec06                	sd	ra,24(sp)
    80003aa4:	e822                	sd	s0,16(sp)
    80003aa6:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003aa8:	fe040613          	addi	a2,s0,-32
    80003aac:	4581                	li	a1,0
    80003aae:	e17ff0ef          	jal	800038c4 <namex>
}
    80003ab2:	60e2                	ld	ra,24(sp)
    80003ab4:	6442                	ld	s0,16(sp)
    80003ab6:	6105                	addi	sp,sp,32
    80003ab8:	8082                	ret

0000000080003aba <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003aba:	1141                	addi	sp,sp,-16
    80003abc:	e406                	sd	ra,8(sp)
    80003abe:	e022                	sd	s0,0(sp)
    80003ac0:	0800                	addi	s0,sp,16
    80003ac2:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003ac4:	4585                	li	a1,1
    80003ac6:	dffff0ef          	jal	800038c4 <namex>
}
    80003aca:	60a2                	ld	ra,8(sp)
    80003acc:	6402                	ld	s0,0(sp)
    80003ace:	0141                	addi	sp,sp,16
    80003ad0:	8082                	ret

0000000080003ad2 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003ad2:	1101                	addi	sp,sp,-32
    80003ad4:	ec06                	sd	ra,24(sp)
    80003ad6:	e822                	sd	s0,16(sp)
    80003ad8:	e426                	sd	s1,8(sp)
    80003ada:	e04a                	sd	s2,0(sp)
    80003adc:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003ade:	0001e917          	auipc	s2,0x1e
    80003ae2:	7fa90913          	addi	s2,s2,2042 # 800222d8 <log>
    80003ae6:	01892583          	lw	a1,24(s2)
    80003aea:	02492503          	lw	a0,36(s2)
    80003aee:	870ff0ef          	jal	80002b5e <bread>
    80003af2:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003af4:	02c92603          	lw	a2,44(s2)
    80003af8:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003afa:	00c05f63          	blez	a2,80003b18 <write_head+0x46>
    80003afe:	0001f717          	auipc	a4,0x1f
    80003b02:	80a70713          	addi	a4,a4,-2038 # 80022308 <log+0x30>
    80003b06:	87aa                	mv	a5,a0
    80003b08:	060a                	slli	a2,a2,0x2
    80003b0a:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003b0c:	4314                	lw	a3,0(a4)
    80003b0e:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003b10:	0711                	addi	a4,a4,4
    80003b12:	0791                	addi	a5,a5,4
    80003b14:	fec79ce3          	bne	a5,a2,80003b0c <write_head+0x3a>
  }
  bwrite(buf);
    80003b18:	8526                	mv	a0,s1
    80003b1a:	91aff0ef          	jal	80002c34 <bwrite>
  brelse(buf);
    80003b1e:	8526                	mv	a0,s1
    80003b20:	946ff0ef          	jal	80002c66 <brelse>
}
    80003b24:	60e2                	ld	ra,24(sp)
    80003b26:	6442                	ld	s0,16(sp)
    80003b28:	64a2                	ld	s1,8(sp)
    80003b2a:	6902                	ld	s2,0(sp)
    80003b2c:	6105                	addi	sp,sp,32
    80003b2e:	8082                	ret

0000000080003b30 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b30:	0001e797          	auipc	a5,0x1e
    80003b34:	7d47a783          	lw	a5,2004(a5) # 80022304 <log+0x2c>
    80003b38:	0af05e63          	blez	a5,80003bf4 <install_trans+0xc4>
{
    80003b3c:	715d                	addi	sp,sp,-80
    80003b3e:	e486                	sd	ra,72(sp)
    80003b40:	e0a2                	sd	s0,64(sp)
    80003b42:	fc26                	sd	s1,56(sp)
    80003b44:	f84a                	sd	s2,48(sp)
    80003b46:	f44e                	sd	s3,40(sp)
    80003b48:	f052                	sd	s4,32(sp)
    80003b4a:	ec56                	sd	s5,24(sp)
    80003b4c:	e85a                	sd	s6,16(sp)
    80003b4e:	e45e                	sd	s7,8(sp)
    80003b50:	0880                	addi	s0,sp,80
    80003b52:	8b2a                	mv	s6,a0
    80003b54:	0001ea97          	auipc	s5,0x1e
    80003b58:	7b4a8a93          	addi	s5,s5,1972 # 80022308 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b5c:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003b5e:	00004b97          	auipc	s7,0x4
    80003b62:	99ab8b93          	addi	s7,s7,-1638 # 800074f8 <etext+0x4f8>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003b66:	0001ea17          	auipc	s4,0x1e
    80003b6a:	772a0a13          	addi	s4,s4,1906 # 800222d8 <log>
    80003b6e:	a025                	j	80003b96 <install_trans+0x66>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003b70:	000aa603          	lw	a2,0(s5)
    80003b74:	85ce                	mv	a1,s3
    80003b76:	855e                	mv	a0,s7
    80003b78:	993fc0ef          	jal	8000050a <printk>
    80003b7c:	a839                	j	80003b9a <install_trans+0x6a>
    brelse(lbuf);
    80003b7e:	854a                	mv	a0,s2
    80003b80:	8e6ff0ef          	jal	80002c66 <brelse>
    brelse(dbuf);
    80003b84:	8526                	mv	a0,s1
    80003b86:	8e0ff0ef          	jal	80002c66 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b8a:	2985                	addiw	s3,s3,1
    80003b8c:	0a91                	addi	s5,s5,4
    80003b8e:	02ca2783          	lw	a5,44(s4)
    80003b92:	04f9d663          	bge	s3,a5,80003bde <install_trans+0xae>
    if (recovering) {
    80003b96:	fc0b1de3          	bnez	s6,80003b70 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003b9a:	018a2583          	lw	a1,24(s4)
    80003b9e:	013585bb          	addw	a1,a1,s3
    80003ba2:	2585                	addiw	a1,a1,1
    80003ba4:	024a2503          	lw	a0,36(s4)
    80003ba8:	fb7fe0ef          	jal	80002b5e <bread>
    80003bac:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003bae:	000aa583          	lw	a1,0(s5)
    80003bb2:	024a2503          	lw	a0,36(s4)
    80003bb6:	fa9fe0ef          	jal	80002b5e <bread>
    80003bba:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003bbc:	40000613          	li	a2,1024
    80003bc0:	05890593          	addi	a1,s2,88
    80003bc4:	05850513          	addi	a0,a0,88
    80003bc8:	928fd0ef          	jal	80000cf0 <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003bcc:	8526                	mv	a0,s1
    80003bce:	866ff0ef          	jal	80002c34 <bwrite>
    if (recovering == 0)
    80003bd2:	fa0b16e3          	bnez	s6,80003b7e <install_trans+0x4e>
      bunpin(dbuf);
    80003bd6:	8526                	mv	a0,s1
    80003bd8:	94aff0ef          	jal	80002d22 <bunpin>
    80003bdc:	b74d                	j	80003b7e <install_trans+0x4e>
}
    80003bde:	60a6                	ld	ra,72(sp)
    80003be0:	6406                	ld	s0,64(sp)
    80003be2:	74e2                	ld	s1,56(sp)
    80003be4:	7942                	ld	s2,48(sp)
    80003be6:	79a2                	ld	s3,40(sp)
    80003be8:	7a02                	ld	s4,32(sp)
    80003bea:	6ae2                	ld	s5,24(sp)
    80003bec:	6b42                	ld	s6,16(sp)
    80003bee:	6ba2                	ld	s7,8(sp)
    80003bf0:	6161                	addi	sp,sp,80
    80003bf2:	8082                	ret
    80003bf4:	8082                	ret

0000000080003bf6 <initlog>:
{
    80003bf6:	7179                	addi	sp,sp,-48
    80003bf8:	f406                	sd	ra,40(sp)
    80003bfa:	f022                	sd	s0,32(sp)
    80003bfc:	ec26                	sd	s1,24(sp)
    80003bfe:	e84a                	sd	s2,16(sp)
    80003c00:	e44e                	sd	s3,8(sp)
    80003c02:	1800                	addi	s0,sp,48
    80003c04:	892a                	mv	s2,a0
    80003c06:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003c08:	0001e497          	auipc	s1,0x1e
    80003c0c:	6d048493          	addi	s1,s1,1744 # 800222d8 <log>
    80003c10:	00004597          	auipc	a1,0x4
    80003c14:	90858593          	addi	a1,a1,-1784 # 80007518 <etext+0x518>
    80003c18:	8526                	mv	a0,s1
    80003c1a:	f41fc0ef          	jal	80000b5a <initlock>
  log.start = sb->logstart;
    80003c1e:	0149a583          	lw	a1,20(s3)
    80003c22:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003c24:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003c28:	854a                	mv	a0,s2
    80003c2a:	f35fe0ef          	jal	80002b5e <bread>
  log.lh.n = lh->n;
    80003c2e:	4d30                	lw	a2,88(a0)
    80003c30:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003c32:	00c05f63          	blez	a2,80003c50 <initlog+0x5a>
    80003c36:	87aa                	mv	a5,a0
    80003c38:	0001e717          	auipc	a4,0x1e
    80003c3c:	6d070713          	addi	a4,a4,1744 # 80022308 <log+0x30>
    80003c40:	060a                	slli	a2,a2,0x2
    80003c42:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003c44:	4ff4                	lw	a3,92(a5)
    80003c46:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003c48:	0791                	addi	a5,a5,4
    80003c4a:	0711                	addi	a4,a4,4
    80003c4c:	fec79ce3          	bne	a5,a2,80003c44 <initlog+0x4e>
  brelse(buf);
    80003c50:	816ff0ef          	jal	80002c66 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003c54:	4505                	li	a0,1
    80003c56:	edbff0ef          	jal	80003b30 <install_trans>
  log.lh.n = 0;
    80003c5a:	0001e797          	auipc	a5,0x1e
    80003c5e:	6a07a523          	sw	zero,1706(a5) # 80022304 <log+0x2c>
  write_head(); // clear the log
    80003c62:	e71ff0ef          	jal	80003ad2 <write_head>
}
    80003c66:	70a2                	ld	ra,40(sp)
    80003c68:	7402                	ld	s0,32(sp)
    80003c6a:	64e2                	ld	s1,24(sp)
    80003c6c:	6942                	ld	s2,16(sp)
    80003c6e:	69a2                	ld	s3,8(sp)
    80003c70:	6145                	addi	sp,sp,48
    80003c72:	8082                	ret

0000000080003c74 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003c74:	1101                	addi	sp,sp,-32
    80003c76:	ec06                	sd	ra,24(sp)
    80003c78:	e822                	sd	s0,16(sp)
    80003c7a:	e426                	sd	s1,8(sp)
    80003c7c:	e04a                	sd	s2,0(sp)
    80003c7e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003c80:	0001e517          	auipc	a0,0x1e
    80003c84:	65850513          	addi	a0,a0,1624 # 800222d8 <log>
    80003c88:	f49fc0ef          	jal	80000bd0 <acquire>
  while (1) {
    if (log.committing) {
    80003c8c:	0001e497          	auipc	s1,0x1e
    80003c90:	64c48493          	addi	s1,s1,1612 # 800222d8 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003c94:	4979                	li	s2,30
    80003c96:	a821                	j	80003cae <begin_op+0x3a>
      sleep_prepare(&log);
    80003c98:	8526                	mv	a0,s1
    80003c9a:	a66fe0ef          	jal	80001f00 <sleep_prepare>
      release(&log.lock);
    80003c9e:	8526                	mv	a0,s1
    80003ca0:	fbdfc0ef          	jal	80000c5c <release>
      sleep();
    80003ca4:	a98fe0ef          	jal	80001f3c <sleep>
      acquire(&log.lock);
    80003ca8:	8526                	mv	a0,s1
    80003caa:	f27fc0ef          	jal	80000bd0 <acquire>
    if (log.committing) {
    80003cae:	509c                	lw	a5,32(s1)
    80003cb0:	f7e5                	bnez	a5,80003c98 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003cb2:	4cd8                	lw	a4,28(s1)
    80003cb4:	2705                	addiw	a4,a4,1
    80003cb6:	0027179b          	slliw	a5,a4,0x2
    80003cba:	9fb9                	addw	a5,a5,a4
    80003cbc:	0017979b          	slliw	a5,a5,0x1
    80003cc0:	54d4                	lw	a3,44(s1)
    80003cc2:	9fb5                	addw	a5,a5,a3
    80003cc4:	00f95e63          	bge	s2,a5,80003ce0 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80003cc8:	8526                	mv	a0,s1
    80003cca:	a36fe0ef          	jal	80001f00 <sleep_prepare>
      release(&log.lock);
    80003cce:	8526                	mv	a0,s1
    80003cd0:	f8dfc0ef          	jal	80000c5c <release>
      sleep();
    80003cd4:	a68fe0ef          	jal	80001f3c <sleep>
      acquire(&log.lock);
    80003cd8:	8526                	mv	a0,s1
    80003cda:	ef7fc0ef          	jal	80000bd0 <acquire>
    80003cde:	bfc1                	j	80003cae <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80003ce0:	0001e517          	auipc	a0,0x1e
    80003ce4:	5f850513          	addi	a0,a0,1528 # 800222d8 <log>
    80003ce8:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003cea:	f73fc0ef          	jal	80000c5c <release>
      break;
    }
  }
}
    80003cee:	60e2                	ld	ra,24(sp)
    80003cf0:	6442                	ld	s0,16(sp)
    80003cf2:	64a2                	ld	s1,8(sp)
    80003cf4:	6902                	ld	s2,0(sp)
    80003cf6:	6105                	addi	sp,sp,32
    80003cf8:	8082                	ret

0000000080003cfa <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003cfa:	7139                	addi	sp,sp,-64
    80003cfc:	fc06                	sd	ra,56(sp)
    80003cfe:	f822                	sd	s0,48(sp)
    80003d00:	f426                	sd	s1,40(sp)
    80003d02:	f04a                	sd	s2,32(sp)
    80003d04:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003d06:	0001e497          	auipc	s1,0x1e
    80003d0a:	5d248493          	addi	s1,s1,1490 # 800222d8 <log>
    80003d0e:	8526                	mv	a0,s1
    80003d10:	ec1fc0ef          	jal	80000bd0 <acquire>
  log.outstanding -= 1;
    80003d14:	4cdc                	lw	a5,28(s1)
    80003d16:	37fd                	addiw	a5,a5,-1
    80003d18:	0007891b          	sext.w	s2,a5
    80003d1c:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80003d1e:	509c                	lw	a5,32(s1)
    80003d20:	e3b1                	bnez	a5,80003d64 <end_op+0x6a>
    panic("log.committing");
  if (log.outstanding == 0) {
    80003d22:	04091a63          	bnez	s2,80003d76 <end_op+0x7c>
    do_commit = 1;
    log.committing = 1;
    80003d26:	0001e497          	auipc	s1,0x1e
    80003d2a:	5b248493          	addi	s1,s1,1458 # 800222d8 <log>
    80003d2e:	4785                	li	a5,1
    80003d30:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003d32:	8526                	mv	a0,s1
    80003d34:	f29fc0ef          	jal	80000c5c <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003d38:	54dc                	lw	a5,44(s1)
    80003d3a:	04f04e63          	bgtz	a5,80003d96 <end_op+0x9c>
    acquire(&log.lock);
    80003d3e:	0001e497          	auipc	s1,0x1e
    80003d42:	59a48493          	addi	s1,s1,1434 # 800222d8 <log>
    80003d46:	8526                	mv	a0,s1
    80003d48:	e89fc0ef          	jal	80000bd0 <acquire>
    log.committing = 0;
    80003d4c:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80003d50:	549c                	lw	a5,40(s1)
    80003d52:	2785                	addiw	a5,a5,1
    80003d54:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80003d56:	8526                	mv	a0,s1
    80003d58:	a14fe0ef          	jal	80001f6c <wakeup>
    release(&log.lock);
    80003d5c:	8526                	mv	a0,s1
    80003d5e:	efffc0ef          	jal	80000c5c <release>
}
    80003d62:	a025                	j	80003d8a <end_op+0x90>
    80003d64:	ec4e                	sd	s3,24(sp)
    80003d66:	e852                	sd	s4,16(sp)
    80003d68:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003d6a:	00003517          	auipc	a0,0x3
    80003d6e:	7b650513          	addi	a0,a0,1974 # 80007520 <etext+0x520>
    80003d72:	a7ffc0ef          	jal	800007f0 <panic>
    wakeup(&log);
    80003d76:	0001e497          	auipc	s1,0x1e
    80003d7a:	56248493          	addi	s1,s1,1378 # 800222d8 <log>
    80003d7e:	8526                	mv	a0,s1
    80003d80:	9ecfe0ef          	jal	80001f6c <wakeup>
  release(&log.lock);
    80003d84:	8526                	mv	a0,s1
    80003d86:	ed7fc0ef          	jal	80000c5c <release>
}
    80003d8a:	70e2                	ld	ra,56(sp)
    80003d8c:	7442                	ld	s0,48(sp)
    80003d8e:	74a2                	ld	s1,40(sp)
    80003d90:	7902                	ld	s2,32(sp)
    80003d92:	6121                	addi	sp,sp,64
    80003d94:	8082                	ret
    80003d96:	ec4e                	sd	s3,24(sp)
    80003d98:	e852                	sd	s4,16(sp)
    80003d9a:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d9c:	0001ea97          	auipc	s5,0x1e
    80003da0:	56ca8a93          	addi	s5,s5,1388 # 80022308 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80003da4:	0001ea17          	auipc	s4,0x1e
    80003da8:	534a0a13          	addi	s4,s4,1332 # 800222d8 <log>
    80003dac:	018a2583          	lw	a1,24(s4)
    80003db0:	012585bb          	addw	a1,a1,s2
    80003db4:	2585                	addiw	a1,a1,1
    80003db6:	024a2503          	lw	a0,36(s4)
    80003dba:	da5fe0ef          	jal	80002b5e <bread>
    80003dbe:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003dc0:	000aa583          	lw	a1,0(s5)
    80003dc4:	024a2503          	lw	a0,36(s4)
    80003dc8:	d97fe0ef          	jal	80002b5e <bread>
    80003dcc:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003dce:	40000613          	li	a2,1024
    80003dd2:	05850593          	addi	a1,a0,88
    80003dd6:	05848513          	addi	a0,s1,88
    80003dda:	f17fc0ef          	jal	80000cf0 <memmove>
    bwrite(to); // write the log
    80003dde:	8526                	mv	a0,s1
    80003de0:	e55fe0ef          	jal	80002c34 <bwrite>
    brelse(from);
    80003de4:	854e                	mv	a0,s3
    80003de6:	e81fe0ef          	jal	80002c66 <brelse>
    brelse(to);
    80003dea:	8526                	mv	a0,s1
    80003dec:	e7bfe0ef          	jal	80002c66 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003df0:	2905                	addiw	s2,s2,1
    80003df2:	0a91                	addi	s5,s5,4
    80003df4:	02ca2783          	lw	a5,44(s4)
    80003df8:	faf94ae3          	blt	s2,a5,80003dac <end_op+0xb2>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80003dfc:	cd7ff0ef          	jal	80003ad2 <write_head>
    install_trans(0); // Now install writes to home locations
    80003e00:	4501                	li	a0,0
    80003e02:	d2fff0ef          	jal	80003b30 <install_trans>
    log.lh.n = 0;
    80003e06:	0001e797          	auipc	a5,0x1e
    80003e0a:	4e07af23          	sw	zero,1278(a5) # 80022304 <log+0x2c>
    write_head(); // Erase the transaction from the log
    80003e0e:	cc5ff0ef          	jal	80003ad2 <write_head>
    80003e12:	69e2                	ld	s3,24(sp)
    80003e14:	6a42                	ld	s4,16(sp)
    80003e16:	6aa2                	ld	s5,8(sp)
    80003e18:	b71d                	j	80003d3e <end_op+0x44>

0000000080003e1a <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003e1a:	1101                	addi	sp,sp,-32
    80003e1c:	ec06                	sd	ra,24(sp)
    80003e1e:	e822                	sd	s0,16(sp)
    80003e20:	e426                	sd	s1,8(sp)
    80003e22:	e04a                	sd	s2,0(sp)
    80003e24:	1000                	addi	s0,sp,32
    80003e26:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003e28:	0001e917          	auipc	s2,0x1e
    80003e2c:	4b090913          	addi	s2,s2,1200 # 800222d8 <log>
    80003e30:	854a                	mv	a0,s2
    80003e32:	d9ffc0ef          	jal	80000bd0 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003e36:	02c92603          	lw	a2,44(s2)
    80003e3a:	47f5                	li	a5,29
    80003e3c:	04c7cc63          	blt	a5,a2,80003e94 <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003e40:	0001e797          	auipc	a5,0x1e
    80003e44:	4b47a783          	lw	a5,1204(a5) # 800222f4 <log+0x1c>
    80003e48:	04f05c63          	blez	a5,80003ea0 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003e4c:	4781                	li	a5,0
    80003e4e:	04c05f63          	blez	a2,80003eac <log_write+0x92>
    if (log.lh.block[i] == b->blockno) // log absorption
    80003e52:	44cc                	lw	a1,12(s1)
    80003e54:	0001e717          	auipc	a4,0x1e
    80003e58:	4b470713          	addi	a4,a4,1204 # 80022308 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80003e5c:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80003e5e:	4314                	lw	a3,0(a4)
    80003e60:	04b68663          	beq	a3,a1,80003eac <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80003e64:	2785                	addiw	a5,a5,1
    80003e66:	0711                	addi	a4,a4,4
    80003e68:	fef61be3          	bne	a2,a5,80003e5e <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003e6c:	0621                	addi	a2,a2,8
    80003e6e:	060a                	slli	a2,a2,0x2
    80003e70:	0001e797          	auipc	a5,0x1e
    80003e74:	46878793          	addi	a5,a5,1128 # 800222d8 <log>
    80003e78:	97b2                	add	a5,a5,a2
    80003e7a:	44d8                	lw	a4,12(s1)
    80003e7c:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80003e7e:	8526                	mv	a0,s1
    80003e80:	e6ffe0ef          	jal	80002cee <bpin>
    log.lh.n++;
    80003e84:	0001e717          	auipc	a4,0x1e
    80003e88:	45470713          	addi	a4,a4,1108 # 800222d8 <log>
    80003e8c:	575c                	lw	a5,44(a4)
    80003e8e:	2785                	addiw	a5,a5,1
    80003e90:	d75c                	sw	a5,44(a4)
    80003e92:	a80d                	j	80003ec4 <log_write+0xaa>
    panic("too big a transaction");
    80003e94:	00003517          	auipc	a0,0x3
    80003e98:	69c50513          	addi	a0,a0,1692 # 80007530 <etext+0x530>
    80003e9c:	955fc0ef          	jal	800007f0 <panic>
    panic("log_write outside of trans");
    80003ea0:	00003517          	auipc	a0,0x3
    80003ea4:	6a850513          	addi	a0,a0,1704 # 80007548 <etext+0x548>
    80003ea8:	949fc0ef          	jal	800007f0 <panic>
  log.lh.block[i] = b->blockno;
    80003eac:	00878693          	addi	a3,a5,8
    80003eb0:	068a                	slli	a3,a3,0x2
    80003eb2:	0001e717          	auipc	a4,0x1e
    80003eb6:	42670713          	addi	a4,a4,1062 # 800222d8 <log>
    80003eba:	9736                	add	a4,a4,a3
    80003ebc:	44d4                	lw	a3,12(s1)
    80003ebe:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80003ec0:	faf60fe3          	beq	a2,a5,80003e7e <log_write+0x64>
  }
  release(&log.lock);
    80003ec4:	0001e517          	auipc	a0,0x1e
    80003ec8:	41450513          	addi	a0,a0,1044 # 800222d8 <log>
    80003ecc:	d91fc0ef          	jal	80000c5c <release>
}
    80003ed0:	60e2                	ld	ra,24(sp)
    80003ed2:	6442                	ld	s0,16(sp)
    80003ed4:	64a2                	ld	s1,8(sp)
    80003ed6:	6902                	ld	s2,0(sp)
    80003ed8:	6105                	addi	sp,sp,32
    80003eda:	8082                	ret

0000000080003edc <sys_sync>:

uint64
sys_sync(void)
{
    80003edc:	1101                	addi	sp,sp,-32
    80003ede:	ec06                	sd	ra,24(sp)
    80003ee0:	e822                	sd	s0,16(sp)
    80003ee2:	e426                	sd	s1,8(sp)
    80003ee4:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003ee6:	0001e497          	auipc	s1,0x1e
    80003eea:	3f248493          	addi	s1,s1,1010 # 800222d8 <log>
    80003eee:	8526                	mv	a0,s1
    80003ef0:	ce1fc0ef          	jal	80000bd0 <acquire>
  if (log.committing || log.outstanding > 0) {
    80003ef4:	509c                	lw	a5,32(s1)
    80003ef6:	e799                	bnez	a5,80003f04 <sys_sync+0x28>
    80003ef8:	0001e797          	auipc	a5,0x1e
    80003efc:	3fc7a783          	lw	a5,1020(a5) # 800222f4 <log+0x1c>
    80003f00:	02f05a63          	blez	a5,80003f34 <sys_sync+0x58>
    80003f04:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80003f06:	0001e917          	auipc	s2,0x1e
    80003f0a:	3fa92903          	lw	s2,1018(s2) # 80022300 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    80003f0e:	0001e497          	auipc	s1,0x1e
    80003f12:	3ca48493          	addi	s1,s1,970 # 800222d8 <log>
    80003f16:	8526                	mv	a0,s1
    80003f18:	fe9fd0ef          	jal	80001f00 <sleep_prepare>
      release(&log.lock);
    80003f1c:	8526                	mv	a0,s1
    80003f1e:	d3ffc0ef          	jal	80000c5c <release>
      sleep();
    80003f22:	81afe0ef          	jal	80001f3c <sleep>
      acquire(&log.lock);
    80003f26:	8526                	mv	a0,s1
    80003f28:	ca9fc0ef          	jal	80000bd0 <acquire>
    while (log.ncommit < n) {
    80003f2c:	549c                	lw	a5,40(s1)
    80003f2e:	fef954e3          	bge	s2,a5,80003f16 <sys_sync+0x3a>
    80003f32:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80003f34:	0001e517          	auipc	a0,0x1e
    80003f38:	3a450513          	addi	a0,a0,932 # 800222d8 <log>
    80003f3c:	d21fc0ef          	jal	80000c5c <release>
  return 0;
}
    80003f40:	4501                	li	a0,0
    80003f42:	60e2                	ld	ra,24(sp)
    80003f44:	6442                	ld	s0,16(sp)
    80003f46:	64a2                	ld	s1,8(sp)
    80003f48:	6105                	addi	sp,sp,32
    80003f4a:	8082                	ret

0000000080003f4c <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003f4c:	1101                	addi	sp,sp,-32
    80003f4e:	ec06                	sd	ra,24(sp)
    80003f50:	e822                	sd	s0,16(sp)
    80003f52:	e426                	sd	s1,8(sp)
    80003f54:	e04a                	sd	s2,0(sp)
    80003f56:	1000                	addi	s0,sp,32
    80003f58:	84aa                	mv	s1,a0
    80003f5a:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003f5c:	00003597          	auipc	a1,0x3
    80003f60:	60c58593          	addi	a1,a1,1548 # 80007568 <etext+0x568>
    80003f64:	0521                	addi	a0,a0,8
    80003f66:	bf5fc0ef          	jal	80000b5a <initlock>
  lk->name = name;
    80003f6a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003f6e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003f72:	0204a423          	sw	zero,40(s1)
}
    80003f76:	60e2                	ld	ra,24(sp)
    80003f78:	6442                	ld	s0,16(sp)
    80003f7a:	64a2                	ld	s1,8(sp)
    80003f7c:	6902                	ld	s2,0(sp)
    80003f7e:	6105                	addi	sp,sp,32
    80003f80:	8082                	ret

0000000080003f82 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003f82:	1101                	addi	sp,sp,-32
    80003f84:	ec06                	sd	ra,24(sp)
    80003f86:	e822                	sd	s0,16(sp)
    80003f88:	e426                	sd	s1,8(sp)
    80003f8a:	e04a                	sd	s2,0(sp)
    80003f8c:	1000                	addi	s0,sp,32
    80003f8e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003f90:	00850913          	addi	s2,a0,8
    80003f94:	854a                	mv	a0,s2
    80003f96:	c3bfc0ef          	jal	80000bd0 <acquire>
  while (lk->locked) {
    80003f9a:	409c                	lw	a5,0(s1)
    80003f9c:	cf91                	beqz	a5,80003fb8 <acquiresleep+0x36>
    sleep_prepare(lk);
    80003f9e:	8526                	mv	a0,s1
    80003fa0:	f61fd0ef          	jal	80001f00 <sleep_prepare>
    release(&lk->lk);
    80003fa4:	854a                	mv	a0,s2
    80003fa6:	cb7fc0ef          	jal	80000c5c <release>
    sleep();
    80003faa:	f93fd0ef          	jal	80001f3c <sleep>
    acquire(&lk->lk);
    80003fae:	854a                	mv	a0,s2
    80003fb0:	c21fc0ef          	jal	80000bd0 <acquire>
  while (lk->locked) {
    80003fb4:	409c                	lw	a5,0(s1)
    80003fb6:	f7e5                	bnez	a5,80003f9e <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003fb8:	4785                	li	a5,1
    80003fba:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003fbc:	927fd0ef          	jal	800018e2 <myproc>
    80003fc0:	591c                	lw	a5,48(a0)
    80003fc2:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80003fc4:	854a                	mv	a0,s2
    80003fc6:	c97fc0ef          	jal	80000c5c <release>
}
    80003fca:	60e2                	ld	ra,24(sp)
    80003fcc:	6442                	ld	s0,16(sp)
    80003fce:	64a2                	ld	s1,8(sp)
    80003fd0:	6902                	ld	s2,0(sp)
    80003fd2:	6105                	addi	sp,sp,32
    80003fd4:	8082                	ret

0000000080003fd6 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80003fd6:	1101                	addi	sp,sp,-32
    80003fd8:	ec06                	sd	ra,24(sp)
    80003fda:	e822                	sd	s0,16(sp)
    80003fdc:	e426                	sd	s1,8(sp)
    80003fde:	e04a                	sd	s2,0(sp)
    80003fe0:	1000                	addi	s0,sp,32
    80003fe2:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003fe4:	00850913          	addi	s2,a0,8
    80003fe8:	854a                	mv	a0,s2
    80003fea:	be7fc0ef          	jal	80000bd0 <acquire>
  lk->locked = 0;
    80003fee:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003ff2:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80003ff6:	8526                	mv	a0,s1
    80003ff8:	f75fd0ef          	jal	80001f6c <wakeup>
  release(&lk->lk);
    80003ffc:	854a                	mv	a0,s2
    80003ffe:	c5ffc0ef          	jal	80000c5c <release>
}
    80004002:	60e2                	ld	ra,24(sp)
    80004004:	6442                	ld	s0,16(sp)
    80004006:	64a2                	ld	s1,8(sp)
    80004008:	6902                	ld	s2,0(sp)
    8000400a:	6105                	addi	sp,sp,32
    8000400c:	8082                	ret

000000008000400e <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000400e:	7179                	addi	sp,sp,-48
    80004010:	f406                	sd	ra,40(sp)
    80004012:	f022                	sd	s0,32(sp)
    80004014:	ec26                	sd	s1,24(sp)
    80004016:	e84a                	sd	s2,16(sp)
    80004018:	1800                	addi	s0,sp,48
    8000401a:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000401c:	00850913          	addi	s2,a0,8
    80004020:	854a                	mv	a0,s2
    80004022:	baffc0ef          	jal	80000bd0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004026:	409c                	lw	a5,0(s1)
    80004028:	ef81                	bnez	a5,80004040 <holdingsleep+0x32>
    8000402a:	4481                	li	s1,0
  release(&lk->lk);
    8000402c:	854a                	mv	a0,s2
    8000402e:	c2ffc0ef          	jal	80000c5c <release>
  return r;
}
    80004032:	8526                	mv	a0,s1
    80004034:	70a2                	ld	ra,40(sp)
    80004036:	7402                	ld	s0,32(sp)
    80004038:	64e2                	ld	s1,24(sp)
    8000403a:	6942                	ld	s2,16(sp)
    8000403c:	6145                	addi	sp,sp,48
    8000403e:	8082                	ret
    80004040:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004042:	0284a983          	lw	s3,40(s1)
    80004046:	89dfd0ef          	jal	800018e2 <myproc>
    8000404a:	5904                	lw	s1,48(a0)
    8000404c:	413484b3          	sub	s1,s1,s3
    80004050:	0014b493          	seqz	s1,s1
    80004054:	69a2                	ld	s3,8(sp)
    80004056:	bfd9                	j	8000402c <holdingsleep+0x1e>

0000000080004058 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004058:	1141                	addi	sp,sp,-16
    8000405a:	e406                	sd	ra,8(sp)
    8000405c:	e022                	sd	s0,0(sp)
    8000405e:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004060:	00003597          	auipc	a1,0x3
    80004064:	51858593          	addi	a1,a1,1304 # 80007578 <etext+0x578>
    80004068:	0001e517          	auipc	a0,0x1e
    8000406c:	3b850513          	addi	a0,a0,952 # 80022420 <ftable>
    80004070:	aebfc0ef          	jal	80000b5a <initlock>
}
    80004074:	60a2                	ld	ra,8(sp)
    80004076:	6402                	ld	s0,0(sp)
    80004078:	0141                	addi	sp,sp,16
    8000407a:	8082                	ret

000000008000407c <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    8000407c:	1101                	addi	sp,sp,-32
    8000407e:	ec06                	sd	ra,24(sp)
    80004080:	e822                	sd	s0,16(sp)
    80004082:	e426                	sd	s1,8(sp)
    80004084:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004086:	0001e517          	auipc	a0,0x1e
    8000408a:	39a50513          	addi	a0,a0,922 # 80022420 <ftable>
    8000408e:	b43fc0ef          	jal	80000bd0 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004092:	0001e497          	auipc	s1,0x1e
    80004096:	3a648493          	addi	s1,s1,934 # 80022438 <ftable+0x18>
    8000409a:	0001f717          	auipc	a4,0x1f
    8000409e:	33e70713          	addi	a4,a4,830 # 800233d8 <disk>
    if (f->ref == 0) {
    800040a2:	40dc                	lw	a5,4(s1)
    800040a4:	cf89                	beqz	a5,800040be <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800040a6:	02848493          	addi	s1,s1,40
    800040aa:	fee49ce3          	bne	s1,a4,800040a2 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800040ae:	0001e517          	auipc	a0,0x1e
    800040b2:	37250513          	addi	a0,a0,882 # 80022420 <ftable>
    800040b6:	ba7fc0ef          	jal	80000c5c <release>
  return 0;
    800040ba:	4481                	li	s1,0
    800040bc:	a809                	j	800040ce <filealloc+0x52>
      f->ref = 1;
    800040be:	4785                	li	a5,1
    800040c0:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800040c2:	0001e517          	auipc	a0,0x1e
    800040c6:	35e50513          	addi	a0,a0,862 # 80022420 <ftable>
    800040ca:	b93fc0ef          	jal	80000c5c <release>
}
    800040ce:	8526                	mv	a0,s1
    800040d0:	60e2                	ld	ra,24(sp)
    800040d2:	6442                	ld	s0,16(sp)
    800040d4:	64a2                	ld	s1,8(sp)
    800040d6:	6105                	addi	sp,sp,32
    800040d8:	8082                	ret

00000000800040da <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800040da:	1101                	addi	sp,sp,-32
    800040dc:	ec06                	sd	ra,24(sp)
    800040de:	e822                	sd	s0,16(sp)
    800040e0:	e426                	sd	s1,8(sp)
    800040e2:	1000                	addi	s0,sp,32
    800040e4:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800040e6:	0001e517          	auipc	a0,0x1e
    800040ea:	33a50513          	addi	a0,a0,826 # 80022420 <ftable>
    800040ee:	ae3fc0ef          	jal	80000bd0 <acquire>
  if (f->ref < 1)
    800040f2:	40dc                	lw	a5,4(s1)
    800040f4:	02f05063          	blez	a5,80004114 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800040f8:	2785                	addiw	a5,a5,1
    800040fa:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800040fc:	0001e517          	auipc	a0,0x1e
    80004100:	32450513          	addi	a0,a0,804 # 80022420 <ftable>
    80004104:	b59fc0ef          	jal	80000c5c <release>
  return f;
}
    80004108:	8526                	mv	a0,s1
    8000410a:	60e2                	ld	ra,24(sp)
    8000410c:	6442                	ld	s0,16(sp)
    8000410e:	64a2                	ld	s1,8(sp)
    80004110:	6105                	addi	sp,sp,32
    80004112:	8082                	ret
    panic("filedup");
    80004114:	00003517          	auipc	a0,0x3
    80004118:	46c50513          	addi	a0,a0,1132 # 80007580 <etext+0x580>
    8000411c:	ed4fc0ef          	jal	800007f0 <panic>

0000000080004120 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004120:	7139                	addi	sp,sp,-64
    80004122:	fc06                	sd	ra,56(sp)
    80004124:	f822                	sd	s0,48(sp)
    80004126:	f426                	sd	s1,40(sp)
    80004128:	0080                	addi	s0,sp,64
    8000412a:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000412c:	0001e517          	auipc	a0,0x1e
    80004130:	2f450513          	addi	a0,a0,756 # 80022420 <ftable>
    80004134:	a9dfc0ef          	jal	80000bd0 <acquire>
  if (f->ref < 1)
    80004138:	40dc                	lw	a5,4(s1)
    8000413a:	04f05a63          	blez	a5,8000418e <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000413e:	37fd                	addiw	a5,a5,-1
    80004140:	0007871b          	sext.w	a4,a5
    80004144:	c0dc                	sw	a5,4(s1)
    80004146:	04e04e63          	bgtz	a4,800041a2 <fileclose+0x82>
    8000414a:	f04a                	sd	s2,32(sp)
    8000414c:	ec4e                	sd	s3,24(sp)
    8000414e:	e852                	sd	s4,16(sp)
    80004150:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004152:	0004a903          	lw	s2,0(s1)
    80004156:	0094ca83          	lbu	s5,9(s1)
    8000415a:	0104ba03          	ld	s4,16(s1)
    8000415e:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004162:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004166:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    8000416a:	0001e517          	auipc	a0,0x1e
    8000416e:	2b650513          	addi	a0,a0,694 # 80022420 <ftable>
    80004172:	aebfc0ef          	jal	80000c5c <release>

  if (ff.type == FD_PIPE) {
    80004176:	4785                	li	a5,1
    80004178:	04f90063          	beq	s2,a5,800041b8 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    8000417c:	3979                	addiw	s2,s2,-2
    8000417e:	4785                	li	a5,1
    80004180:	0527f563          	bgeu	a5,s2,800041ca <fileclose+0xaa>
    80004184:	7902                	ld	s2,32(sp)
    80004186:	69e2                	ld	s3,24(sp)
    80004188:	6a42                	ld	s4,16(sp)
    8000418a:	6aa2                	ld	s5,8(sp)
    8000418c:	a00d                	j	800041ae <fileclose+0x8e>
    8000418e:	f04a                	sd	s2,32(sp)
    80004190:	ec4e                	sd	s3,24(sp)
    80004192:	e852                	sd	s4,16(sp)
    80004194:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004196:	00003517          	auipc	a0,0x3
    8000419a:	3f250513          	addi	a0,a0,1010 # 80007588 <etext+0x588>
    8000419e:	e52fc0ef          	jal	800007f0 <panic>
    release(&ftable.lock);
    800041a2:	0001e517          	auipc	a0,0x1e
    800041a6:	27e50513          	addi	a0,a0,638 # 80022420 <ftable>
    800041aa:	ab3fc0ef          	jal	80000c5c <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800041ae:	70e2                	ld	ra,56(sp)
    800041b0:	7442                	ld	s0,48(sp)
    800041b2:	74a2                	ld	s1,40(sp)
    800041b4:	6121                	addi	sp,sp,64
    800041b6:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800041b8:	85d6                	mv	a1,s5
    800041ba:	8552                	mv	a0,s4
    800041bc:	358000ef          	jal	80004514 <pipeclose>
    800041c0:	7902                	ld	s2,32(sp)
    800041c2:	69e2                	ld	s3,24(sp)
    800041c4:	6a42                	ld	s4,16(sp)
    800041c6:	6aa2                	ld	s5,8(sp)
    800041c8:	b7dd                	j	800041ae <fileclose+0x8e>
    begin_op();
    800041ca:	aabff0ef          	jal	80003c74 <begin_op>
    iput(ff.ip);
    800041ce:	854e                	mv	a0,s3
    800041d0:	9dcff0ef          	jal	800033ac <iput>
    end_op();
    800041d4:	b27ff0ef          	jal	80003cfa <end_op>
    800041d8:	7902                	ld	s2,32(sp)
    800041da:	69e2                	ld	s3,24(sp)
    800041dc:	6a42                	ld	s4,16(sp)
    800041de:	6aa2                	ld	s5,8(sp)
    800041e0:	b7f9                	j	800041ae <fileclose+0x8e>

00000000800041e2 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800041e2:	715d                	addi	sp,sp,-80
    800041e4:	e486                	sd	ra,72(sp)
    800041e6:	e0a2                	sd	s0,64(sp)
    800041e8:	fc26                	sd	s1,56(sp)
    800041ea:	f44e                	sd	s3,40(sp)
    800041ec:	0880                	addi	s0,sp,80
    800041ee:	84aa                	mv	s1,a0
    800041f0:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800041f2:	ef0fd0ef          	jal	800018e2 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    800041f6:	409c                	lw	a5,0(s1)
    800041f8:	37f9                	addiw	a5,a5,-2
    800041fa:	4705                	li	a4,1
    800041fc:	04f76863          	bltu	a4,a5,8000424c <filestat+0x6a>
    80004200:	f84a                	sd	s2,48(sp)
    80004202:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004204:	4661                	li	a2,24
    80004206:	4581                	li	a1,0
    80004208:	fb840513          	addi	a0,s0,-72
    8000420c:	a89fc0ef          	jal	80000c94 <memset>
    ilock(f->ip);
    80004210:	6c88                	ld	a0,24(s1)
    80004212:	818ff0ef          	jal	8000322a <ilock>
    stati(f->ip, &st);
    80004216:	fb840593          	addi	a1,s0,-72
    8000421a:	6c88                	ld	a0,24(s1)
    8000421c:	bbcff0ef          	jal	800035d8 <stati>
    iunlock(f->ip);
    80004220:	6c88                	ld	a0,24(s1)
    80004222:	8b6ff0ef          	jal	800032d8 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004226:	4761                	li	a4,24
    80004228:	fb840693          	addi	a3,s0,-72
    8000422c:	864e                	mv	a2,s3
    8000422e:	04893583          	ld	a1,72(s2)
    80004232:	05093503          	ld	a0,80(s2)
    80004236:	ae2fd0ef          	jal	80001518 <copyout>
    8000423a:	41f5551b          	sraiw	a0,a0,0x1f
    8000423e:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004240:	60a6                	ld	ra,72(sp)
    80004242:	6406                	ld	s0,64(sp)
    80004244:	74e2                	ld	s1,56(sp)
    80004246:	79a2                	ld	s3,40(sp)
    80004248:	6161                	addi	sp,sp,80
    8000424a:	8082                	ret
  return -1;
    8000424c:	557d                	li	a0,-1
    8000424e:	bfcd                	j	80004240 <filestat+0x5e>

0000000080004250 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004250:	7179                	addi	sp,sp,-48
    80004252:	f406                	sd	ra,40(sp)
    80004254:	f022                	sd	s0,32(sp)
    80004256:	e84a                	sd	s2,16(sp)
    80004258:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    8000425a:	00854783          	lbu	a5,8(a0)
    8000425e:	c3c5                	beqz	a5,800042fe <fileread+0xae>
    80004260:	ec26                	sd	s1,24(sp)
    80004262:	e44e                	sd	s3,8(sp)
    80004264:	84aa                	mv	s1,a0
    80004266:	89ae                	mv	s3,a1
    80004268:	8932                	mv	s2,a2
    8000426a:	08064c63          	bltz	a2,80004302 <fileread+0xb2>
    return -1;

  if (f->type == FD_PIPE) {
    8000426e:	411c                	lw	a5,0(a0)
    80004270:	4705                	li	a4,1
    80004272:	04e78363          	beq	a5,a4,800042b8 <fileread+0x68>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004276:	470d                	li	a4,3
    80004278:	04e78763          	beq	a5,a4,800042c6 <fileread+0x76>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000427c:	4709                	li	a4,2
    8000427e:	06e79a63          	bne	a5,a4,800042f2 <fileread+0xa2>
    ilock(f->ip);
    80004282:	6d08                	ld	a0,24(a0)
    80004284:	fa7fe0ef          	jal	8000322a <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004288:	874a                	mv	a4,s2
    8000428a:	5094                	lw	a3,32(s1)
    8000428c:	864e                	mv	a2,s3
    8000428e:	4585                	li	a1,1
    80004290:	6c88                	ld	a0,24(s1)
    80004292:	b70ff0ef          	jal	80003602 <readi>
    80004296:	892a                	mv	s2,a0
    80004298:	00a05563          	blez	a0,800042a2 <fileread+0x52>
      f->off += r;
    8000429c:	509c                	lw	a5,32(s1)
    8000429e:	9fa9                	addw	a5,a5,a0
    800042a0:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800042a2:	6c88                	ld	a0,24(s1)
    800042a4:	834ff0ef          	jal	800032d8 <iunlock>
    800042a8:	64e2                	ld	s1,24(sp)
    800042aa:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800042ac:	854a                	mv	a0,s2
    800042ae:	70a2                	ld	ra,40(sp)
    800042b0:	7402                	ld	s0,32(sp)
    800042b2:	6942                	ld	s2,16(sp)
    800042b4:	6145                	addi	sp,sp,48
    800042b6:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800042b8:	6908                	ld	a0,16(a0)
    800042ba:	3b6000ef          	jal	80004670 <piperead>
    800042be:	892a                	mv	s2,a0
    800042c0:	64e2                	ld	s1,24(sp)
    800042c2:	69a2                	ld	s3,8(sp)
    800042c4:	b7e5                	j	800042ac <fileread+0x5c>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800042c6:	02451783          	lh	a5,36(a0)
    800042ca:	03079693          	slli	a3,a5,0x30
    800042ce:	92c1                	srli	a3,a3,0x30
    800042d0:	4725                	li	a4,9
    800042d2:	02d76c63          	bltu	a4,a3,8000430a <fileread+0xba>
    800042d6:	0792                	slli	a5,a5,0x4
    800042d8:	0001e717          	auipc	a4,0x1e
    800042dc:	0a870713          	addi	a4,a4,168 # 80022380 <devsw>
    800042e0:	97ba                	add	a5,a5,a4
    800042e2:	639c                	ld	a5,0(a5)
    800042e4:	c79d                	beqz	a5,80004312 <fileread+0xc2>
    r = devsw[f->major].read(1, addr, n);
    800042e6:	4505                	li	a0,1
    800042e8:	9782                	jalr	a5
    800042ea:	892a                	mv	s2,a0
    800042ec:	64e2                	ld	s1,24(sp)
    800042ee:	69a2                	ld	s3,8(sp)
    800042f0:	bf75                	j	800042ac <fileread+0x5c>
    panic("fileread");
    800042f2:	00003517          	auipc	a0,0x3
    800042f6:	2a650513          	addi	a0,a0,678 # 80007598 <etext+0x598>
    800042fa:	cf6fc0ef          	jal	800007f0 <panic>
    return -1;
    800042fe:	597d                	li	s2,-1
    80004300:	b775                	j	800042ac <fileread+0x5c>
    80004302:	597d                	li	s2,-1
    80004304:	64e2                	ld	s1,24(sp)
    80004306:	69a2                	ld	s3,8(sp)
    80004308:	b755                	j	800042ac <fileread+0x5c>
      return -1;
    8000430a:	597d                	li	s2,-1
    8000430c:	64e2                	ld	s1,24(sp)
    8000430e:	69a2                	ld	s3,8(sp)
    80004310:	bf71                	j	800042ac <fileread+0x5c>
    80004312:	597d                	li	s2,-1
    80004314:	64e2                	ld	s1,24(sp)
    80004316:	69a2                	ld	s3,8(sp)
    80004318:	bf51                	j	800042ac <fileread+0x5c>

000000008000431a <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    8000431a:	00954783          	lbu	a5,9(a0)
    8000431e:	10078663          	beqz	a5,8000442a <filewrite+0x110>
{
    80004322:	715d                	addi	sp,sp,-80
    80004324:	e486                	sd	ra,72(sp)
    80004326:	e0a2                	sd	s0,64(sp)
    80004328:	f84a                	sd	s2,48(sp)
    8000432a:	f052                	sd	s4,32(sp)
    8000432c:	e85a                	sd	s6,16(sp)
    8000432e:	0880                	addi	s0,sp,80
    80004330:	892a                	mv	s2,a0
    80004332:	8b2e                	mv	s6,a1
    80004334:	8a32                	mv	s4,a2
  if (f->writable == 0 || n < 0)
    80004336:	0e064c63          	bltz	a2,8000442e <filewrite+0x114>
    return -1;

  if (f->type == FD_PIPE) {
    8000433a:	411c                	lw	a5,0(a0)
    8000433c:	4705                	li	a4,1
    8000433e:	02e78763          	beq	a5,a4,8000436c <filewrite+0x52>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004342:	470d                	li	a4,3
    80004344:	02e78863          	beq	a5,a4,80004374 <filewrite+0x5a>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004348:	4709                	li	a4,2
    8000434a:	0ce79563          	bne	a5,a4,80004414 <filewrite+0xfa>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    8000434e:	0ec05663          	blez	a2,8000443a <filewrite+0x120>
    80004352:	fc26                	sd	s1,56(sp)
    80004354:	f44e                	sd	s3,40(sp)
    80004356:	ec56                	sd	s5,24(sp)
    80004358:	e45e                	sd	s7,8(sp)
    8000435a:	e062                	sd	s8,0(sp)
    int i = 0;
    8000435c:	4981                	li	s3,0
      int n1 = n - i;
      if (n1 > max)
    8000435e:	6b85                	lui	s7,0x1
    80004360:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004364:	6c05                	lui	s8,0x1
    80004366:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    8000436a:	a8b5                	j	800043e6 <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    8000436c:	6908                	ld	a0,16(a0)
    8000436e:	1fe000ef          	jal	8000456c <pipewrite>
    80004372:	a851                	j	80004406 <filewrite+0xec>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004374:	02451783          	lh	a5,36(a0)
    80004378:	03079693          	slli	a3,a5,0x30
    8000437c:	92c1                	srli	a3,a3,0x30
    8000437e:	4725                	li	a4,9
    80004380:	0ad76963          	bltu	a4,a3,80004432 <filewrite+0x118>
    80004384:	0792                	slli	a5,a5,0x4
    80004386:	0001e717          	auipc	a4,0x1e
    8000438a:	ffa70713          	addi	a4,a4,-6 # 80022380 <devsw>
    8000438e:	97ba                	add	a5,a5,a4
    80004390:	679c                	ld	a5,8(a5)
    80004392:	c3d5                	beqz	a5,80004436 <filewrite+0x11c>
    ret = devsw[f->major].write(1, addr, n);
    80004394:	4505                	li	a0,1
    80004396:	9782                	jalr	a5
    80004398:	a0bd                	j	80004406 <filewrite+0xec>
      if (n1 > max)
    8000439a:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    8000439e:	8d7ff0ef          	jal	80003c74 <begin_op>
      ilock(f->ip);
    800043a2:	01893503          	ld	a0,24(s2)
    800043a6:	e85fe0ef          	jal	8000322a <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800043aa:	8756                	mv	a4,s5
    800043ac:	02092683          	lw	a3,32(s2)
    800043b0:	01698633          	add	a2,s3,s6
    800043b4:	4585                	li	a1,1
    800043b6:	01893503          	ld	a0,24(s2)
    800043ba:	b44ff0ef          	jal	800036fe <writei>
    800043be:	84aa                	mv	s1,a0
    800043c0:	00a05763          	blez	a0,800043ce <filewrite+0xb4>
        f->off += r;
    800043c4:	02092783          	lw	a5,32(s2)
    800043c8:	9fa9                	addw	a5,a5,a0
    800043ca:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800043ce:	01893503          	ld	a0,24(s2)
    800043d2:	f07fe0ef          	jal	800032d8 <iunlock>
      end_op();
    800043d6:	925ff0ef          	jal	80003cfa <end_op>

      if (r != n1) {
    800043da:	009a9e63          	bne	s5,s1,800043f6 <filewrite+0xdc>
        // error from writei
        break;
      }
      i += r;
    800043de:	013489bb          	addw	s3,s1,s3
    while (i < n) {
    800043e2:	0149da63          	bge	s3,s4,800043f6 <filewrite+0xdc>
      int n1 = n - i;
    800043e6:	413a04bb          	subw	s1,s4,s3
      if (n1 > max)
    800043ea:	0004879b          	sext.w	a5,s1
    800043ee:	fafbd6e3          	bge	s7,a5,8000439a <filewrite+0x80>
    800043f2:	84e2                	mv	s1,s8
    800043f4:	b75d                	j	8000439a <filewrite+0x80>
    }
    ret = (i == n ? n : -1);
    800043f6:	053a1463          	bne	s4,s3,8000443e <filewrite+0x124>
    800043fa:	8552                	mv	a0,s4
    800043fc:	74e2                	ld	s1,56(sp)
    800043fe:	79a2                	ld	s3,40(sp)
    80004400:	6ae2                	ld	s5,24(sp)
    80004402:	6ba2                	ld	s7,8(sp)
    80004404:	6c02                	ld	s8,0(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004406:	60a6                	ld	ra,72(sp)
    80004408:	6406                	ld	s0,64(sp)
    8000440a:	7942                	ld	s2,48(sp)
    8000440c:	7a02                	ld	s4,32(sp)
    8000440e:	6b42                	ld	s6,16(sp)
    80004410:	6161                	addi	sp,sp,80
    80004412:	8082                	ret
    80004414:	fc26                	sd	s1,56(sp)
    80004416:	f44e                	sd	s3,40(sp)
    80004418:	ec56                	sd	s5,24(sp)
    8000441a:	e45e                	sd	s7,8(sp)
    8000441c:	e062                	sd	s8,0(sp)
    panic("filewrite");
    8000441e:	00003517          	auipc	a0,0x3
    80004422:	18a50513          	addi	a0,a0,394 # 800075a8 <etext+0x5a8>
    80004426:	bcafc0ef          	jal	800007f0 <panic>
    return -1;
    8000442a:	557d                	li	a0,-1
}
    8000442c:	8082                	ret
    return -1;
    8000442e:	557d                	li	a0,-1
    80004430:	bfd9                	j	80004406 <filewrite+0xec>
      return -1;
    80004432:	557d                	li	a0,-1
    80004434:	bfc9                	j	80004406 <filewrite+0xec>
    80004436:	557d                	li	a0,-1
    80004438:	b7f9                	j	80004406 <filewrite+0xec>
    ret = (i == n ? n : -1);
    8000443a:	8532                	mv	a0,a2
    8000443c:	b7e9                	j	80004406 <filewrite+0xec>
    8000443e:	557d                	li	a0,-1
    80004440:	74e2                	ld	s1,56(sp)
    80004442:	79a2                	ld	s3,40(sp)
    80004444:	6ae2                	ld	s5,24(sp)
    80004446:	6ba2                	ld	s7,8(sp)
    80004448:	6c02                	ld	s8,0(sp)
    8000444a:	bf75                	j	80004406 <filewrite+0xec>

000000008000444c <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000444c:	7179                	addi	sp,sp,-48
    8000444e:	f406                	sd	ra,40(sp)
    80004450:	f022                	sd	s0,32(sp)
    80004452:	ec26                	sd	s1,24(sp)
    80004454:	e052                	sd	s4,0(sp)
    80004456:	1800                	addi	s0,sp,48
    80004458:	84aa                	mv	s1,a0
    8000445a:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000445c:	0005b023          	sd	zero,0(a1)
    80004460:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004464:	c19ff0ef          	jal	8000407c <filealloc>
    80004468:	e088                	sd	a0,0(s1)
    8000446a:	c549                	beqz	a0,800044f4 <pipealloc+0xa8>
    8000446c:	c11ff0ef          	jal	8000407c <filealloc>
    80004470:	00aa3023          	sd	a0,0(s4)
    80004474:	cd25                	beqz	a0,800044ec <pipealloc+0xa0>
    80004476:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004478:	e92fc0ef          	jal	80000b0a <kalloc>
    8000447c:	892a                	mv	s2,a0
    8000447e:	c12d                	beqz	a0,800044e0 <pipealloc+0x94>
    80004480:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004482:	4985                	li	s3,1
    80004484:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004488:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000448c:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004490:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004494:	00003597          	auipc	a1,0x3
    80004498:	12458593          	addi	a1,a1,292 # 800075b8 <etext+0x5b8>
    8000449c:	ebefc0ef          	jal	80000b5a <initlock>
  (*f0)->type = FD_PIPE;
    800044a0:	609c                	ld	a5,0(s1)
    800044a2:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800044a6:	609c                	ld	a5,0(s1)
    800044a8:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800044ac:	609c                	ld	a5,0(s1)
    800044ae:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800044b2:	609c                	ld	a5,0(s1)
    800044b4:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800044b8:	000a3783          	ld	a5,0(s4)
    800044bc:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800044c0:	000a3783          	ld	a5,0(s4)
    800044c4:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800044c8:	000a3783          	ld	a5,0(s4)
    800044cc:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800044d0:	000a3783          	ld	a5,0(s4)
    800044d4:	0127b823          	sd	s2,16(a5)
  return 0;
    800044d8:	4501                	li	a0,0
    800044da:	6942                	ld	s2,16(sp)
    800044dc:	69a2                	ld	s3,8(sp)
    800044de:	a01d                	j	80004504 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    800044e0:	6088                	ld	a0,0(s1)
    800044e2:	c119                	beqz	a0,800044e8 <pipealloc+0x9c>
    800044e4:	6942                	ld	s2,16(sp)
    800044e6:	a029                	j	800044f0 <pipealloc+0xa4>
    800044e8:	6942                	ld	s2,16(sp)
    800044ea:	a029                	j	800044f4 <pipealloc+0xa8>
    800044ec:	6088                	ld	a0,0(s1)
    800044ee:	c10d                	beqz	a0,80004510 <pipealloc+0xc4>
    fileclose(*f0);
    800044f0:	c31ff0ef          	jal	80004120 <fileclose>
  if (*f1)
    800044f4:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800044f8:	557d                	li	a0,-1
  if (*f1)
    800044fa:	c789                	beqz	a5,80004504 <pipealloc+0xb8>
    fileclose(*f1);
    800044fc:	853e                	mv	a0,a5
    800044fe:	c23ff0ef          	jal	80004120 <fileclose>
  return -1;
    80004502:	557d                	li	a0,-1
}
    80004504:	70a2                	ld	ra,40(sp)
    80004506:	7402                	ld	s0,32(sp)
    80004508:	64e2                	ld	s1,24(sp)
    8000450a:	6a02                	ld	s4,0(sp)
    8000450c:	6145                	addi	sp,sp,48
    8000450e:	8082                	ret
  return -1;
    80004510:	557d                	li	a0,-1
    80004512:	bfcd                	j	80004504 <pipealloc+0xb8>

0000000080004514 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004514:	1101                	addi	sp,sp,-32
    80004516:	ec06                	sd	ra,24(sp)
    80004518:	e822                	sd	s0,16(sp)
    8000451a:	e426                	sd	s1,8(sp)
    8000451c:	e04a                	sd	s2,0(sp)
    8000451e:	1000                	addi	s0,sp,32
    80004520:	84aa                	mv	s1,a0
    80004522:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004524:	eacfc0ef          	jal	80000bd0 <acquire>
  if (writable) {
    80004528:	02090763          	beqz	s2,80004556 <pipeclose+0x42>
    pi->writeopen = 0;
    8000452c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004530:	21848513          	addi	a0,s1,536
    80004534:	a39fd0ef          	jal	80001f6c <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004538:	2204b783          	ld	a5,544(s1)
    8000453c:	e785                	bnez	a5,80004564 <pipeclose+0x50>
    release(&pi->lock);
    8000453e:	8526                	mv	a0,s1
    80004540:	f1cfc0ef          	jal	80000c5c <release>
    kfree((char *)pi);
    80004544:	8526                	mv	a0,s1
    80004546:	ce2fc0ef          	jal	80000a28 <kfree>
  } else
    release(&pi->lock);
}
    8000454a:	60e2                	ld	ra,24(sp)
    8000454c:	6442                	ld	s0,16(sp)
    8000454e:	64a2                	ld	s1,8(sp)
    80004550:	6902                	ld	s2,0(sp)
    80004552:	6105                	addi	sp,sp,32
    80004554:	8082                	ret
    pi->readopen = 0;
    80004556:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    8000455a:	21c48513          	addi	a0,s1,540
    8000455e:	a0ffd0ef          	jal	80001f6c <wakeup>
    80004562:	bfd9                	j	80004538 <pipeclose+0x24>
    release(&pi->lock);
    80004564:	8526                	mv	a0,s1
    80004566:	ef6fc0ef          	jal	80000c5c <release>
}
    8000456a:	b7c5                	j	8000454a <pipeclose+0x36>

000000008000456c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    8000456c:	711d                	addi	sp,sp,-96
    8000456e:	ec86                	sd	ra,88(sp)
    80004570:	e8a2                	sd	s0,80(sp)
    80004572:	e4a6                	sd	s1,72(sp)
    80004574:	e0ca                	sd	s2,64(sp)
    80004576:	fc4e                	sd	s3,56(sp)
    80004578:	f852                	sd	s4,48(sp)
    8000457a:	f456                	sd	s5,40(sp)
    8000457c:	1080                	addi	s0,sp,96
    8000457e:	84aa                	mv	s1,a0
    80004580:	8aae                	mv	s5,a1
    80004582:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004584:	b5efd0ef          	jal	800018e2 <myproc>
    80004588:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    8000458a:	8526                	mv	a0,s1
    8000458c:	e44fc0ef          	jal	80000bd0 <acquire>
  while (i < n) {
    80004590:	0d405e63          	blez	s4,8000466c <pipewrite+0x100>
    80004594:	f05a                	sd	s6,32(sp)
    80004596:	ec5e                	sd	s7,24(sp)
    80004598:	e862                	sd	s8,16(sp)
  int i = 0;
    8000459a:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    8000459c:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    8000459e:	21848c13          	addi	s8,s1,536
      sleep_prepare(&pi->nwrite);
    800045a2:	21c48b93          	addi	s7,s1,540
    800045a6:	a091                	j	800045ea <pipewrite+0x7e>
      release(&pi->lock);
    800045a8:	8526                	mv	a0,s1
    800045aa:	eb2fc0ef          	jal	80000c5c <release>
      return -1;
    800045ae:	597d                	li	s2,-1
    800045b0:	7b02                	ld	s6,32(sp)
    800045b2:	6be2                	ld	s7,24(sp)
    800045b4:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    800045b6:	854a                	mv	a0,s2
    800045b8:	60e6                	ld	ra,88(sp)
    800045ba:	6446                	ld	s0,80(sp)
    800045bc:	64a6                	ld	s1,72(sp)
    800045be:	6906                	ld	s2,64(sp)
    800045c0:	79e2                	ld	s3,56(sp)
    800045c2:	7a42                	ld	s4,48(sp)
    800045c4:	7aa2                	ld	s5,40(sp)
    800045c6:	6125                	addi	sp,sp,96
    800045c8:	8082                	ret
      wakeup(&pi->nread);
    800045ca:	8562                	mv	a0,s8
    800045cc:	9a1fd0ef          	jal	80001f6c <wakeup>
      sleep_prepare(&pi->nwrite);
    800045d0:	855e                	mv	a0,s7
    800045d2:	92ffd0ef          	jal	80001f00 <sleep_prepare>
      release(&pi->lock);
    800045d6:	8526                	mv	a0,s1
    800045d8:	e84fc0ef          	jal	80000c5c <release>
      sleep();
    800045dc:	961fd0ef          	jal	80001f3c <sleep>
      acquire(&pi->lock);
    800045e0:	8526                	mv	a0,s1
    800045e2:	deefc0ef          	jal	80000bd0 <acquire>
  while (i < n) {
    800045e6:	07495863          	bge	s2,s4,80004656 <pipewrite+0xea>
    if (pi->readopen == 0 || killed(pr)) {
    800045ea:	2204a783          	lw	a5,544(s1)
    800045ee:	dfcd                	beqz	a5,800045a8 <pipewrite+0x3c>
    800045f0:	854e                	mv	a0,s3
    800045f2:	b69fd0ef          	jal	8000215a <killed>
    800045f6:	f94d                	bnez	a0,800045a8 <pipewrite+0x3c>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    800045f8:	2184a783          	lw	a5,536(s1)
    800045fc:	21c4a703          	lw	a4,540(s1)
    80004600:	2007879b          	addiw	a5,a5,512
    80004604:	fcf703e3          	beq	a4,a5,800045ca <pipewrite+0x5e>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004608:	4705                	li	a4,1
    8000460a:	015906b3          	add	a3,s2,s5
    8000460e:	faf40613          	addi	a2,s0,-81
    80004612:	0489b583          	ld	a1,72(s3)
    80004616:	0509b503          	ld	a0,80(s3)
    8000461a:	febfc0ef          	jal	80001604 <copyin>
    8000461e:	03650163          	beq	a0,s6,80004640 <pipewrite+0xd4>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004622:	21c4a783          	lw	a5,540(s1)
    80004626:	0017871b          	addiw	a4,a5,1
    8000462a:	20e4ae23          	sw	a4,540(s1)
    8000462e:	1ff7f793          	andi	a5,a5,511
    80004632:	97a6                	add	a5,a5,s1
    80004634:	faf44703          	lbu	a4,-81(s0)
    80004638:	00e78c23          	sb	a4,24(a5)
      i++;
    8000463c:	2905                	addiw	s2,s2,1
    8000463e:	b765                	j	800045e6 <pipewrite+0x7a>
        if (i == 0)
    80004640:	00090663          	beqz	s2,8000464c <pipewrite+0xe0>
    80004644:	7b02                	ld	s6,32(sp)
    80004646:	6be2                	ld	s7,24(sp)
    80004648:	6c42                	ld	s8,16(sp)
    8000464a:	a809                	j	8000465c <pipewrite+0xf0>
          i = -1;
    8000464c:	892a                	mv	s2,a0
        break;
    8000464e:	7b02                	ld	s6,32(sp)
    80004650:	6be2                	ld	s7,24(sp)
    80004652:	6c42                	ld	s8,16(sp)
    80004654:	a021                	j	8000465c <pipewrite+0xf0>
    80004656:	7b02                	ld	s6,32(sp)
    80004658:	6be2                	ld	s7,24(sp)
    8000465a:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    8000465c:	21848513          	addi	a0,s1,536
    80004660:	90dfd0ef          	jal	80001f6c <wakeup>
  release(&pi->lock);
    80004664:	8526                	mv	a0,s1
    80004666:	df6fc0ef          	jal	80000c5c <release>
  return i;
    8000466a:	b7b1                	j	800045b6 <pipewrite+0x4a>
  int i = 0;
    8000466c:	4901                	li	s2,0
    8000466e:	b7fd                	j	8000465c <pipewrite+0xf0>

0000000080004670 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004670:	715d                	addi	sp,sp,-80
    80004672:	e486                	sd	ra,72(sp)
    80004674:	e0a2                	sd	s0,64(sp)
    80004676:	fc26                	sd	s1,56(sp)
    80004678:	f84a                	sd	s2,48(sp)
    8000467a:	f44e                	sd	s3,40(sp)
    8000467c:	f052                	sd	s4,32(sp)
    8000467e:	ec56                	sd	s5,24(sp)
    80004680:	e85a                	sd	s6,16(sp)
    80004682:	0880                	addi	s0,sp,80
    80004684:	84aa                	mv	s1,a0
    80004686:	8a2e                	mv	s4,a1
    80004688:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    8000468a:	a58fd0ef          	jal	800018e2 <myproc>
    8000468e:	89aa                	mv	s3,a0
  char ch;

  acquire(&pi->lock);
    80004690:	8526                	mv	a0,s1
    80004692:	d3efc0ef          	jal	80000bd0 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004696:	21848b13          	addi	s6,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    8000469a:	4901                	li	s2,0
    8000469c:	09505663          	blez	s5,80004728 <piperead+0xb8>
    800046a0:	2184a703          	lw	a4,536(s1)
    800046a4:	21c4a783          	lw	a5,540(s1)
    800046a8:	02f71b63          	bne	a4,a5,800046de <piperead+0x6e>
    800046ac:	2244a903          	lw	s2,548(s1)
    800046b0:	02090863          	beqz	s2,800046e0 <piperead+0x70>
    if (killed(pr)) {
    800046b4:	854e                	mv	a0,s3
    800046b6:	aa5fd0ef          	jal	8000215a <killed>
    800046ba:	ed09                	bnez	a0,800046d4 <piperead+0x64>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    800046bc:	855a                	mv	a0,s6
    800046be:	843fd0ef          	jal	80001f00 <sleep_prepare>
    release(&pi->lock);
    800046c2:	8526                	mv	a0,s1
    800046c4:	d98fc0ef          	jal	80000c5c <release>
    sleep();
    800046c8:	875fd0ef          	jal	80001f3c <sleep>
    acquire(&pi->lock);
    800046cc:	8526                	mv	a0,s1
    800046ce:	d02fc0ef          	jal	80000bd0 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    800046d2:	b7f9                	j	800046a0 <piperead+0x30>
      release(&pi->lock);
    800046d4:	8526                	mv	a0,s1
    800046d6:	d86fc0ef          	jal	80000c5c <release>
      return -1;
    800046da:	597d                	li	s2,-1
    800046dc:	a8a9                	j	80004736 <piperead+0xc6>
    800046de:	4901                	li	s2,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    800046e0:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    800046e2:	2184a783          	lw	a5,536(s1)
    800046e6:	21c4a703          	lw	a4,540(s1)
    800046ea:	02f70f63          	beq	a4,a5,80004728 <piperead+0xb8>
    ch = pi->data[pi->nread % PIPESIZE];
    800046ee:	1ff7f793          	andi	a5,a5,511
    800046f2:	97a6                	add	a5,a5,s1
    800046f4:	0187c783          	lbu	a5,24(a5)
    800046f8:	faf40fa3          	sb	a5,-65(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    800046fc:	4705                	li	a4,1
    800046fe:	fbf40693          	addi	a3,s0,-65
    80004702:	8652                	mv	a2,s4
    80004704:	0489b583          	ld	a1,72(s3)
    80004708:	0509b503          	ld	a0,80(s3)
    8000470c:	e0dfc0ef          	jal	80001518 <copyout>
    80004710:	03650e63          	beq	a0,s6,8000474c <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004714:	2184a783          	lw	a5,536(s1)
    80004718:	2785                	addiw	a5,a5,1
    8000471a:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    8000471e:	2905                	addiw	s2,s2,1
    80004720:	0a05                	addi	s4,s4,1
    80004722:	fd2a90e3          	bne	s5,s2,800046e2 <piperead+0x72>
    80004726:	8956                	mv	s2,s5
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004728:	21c48513          	addi	a0,s1,540
    8000472c:	841fd0ef          	jal	80001f6c <wakeup>
  release(&pi->lock);
    80004730:	8526                	mv	a0,s1
    80004732:	d2afc0ef          	jal	80000c5c <release>
  return i;
}
    80004736:	854a                	mv	a0,s2
    80004738:	60a6                	ld	ra,72(sp)
    8000473a:	6406                	ld	s0,64(sp)
    8000473c:	74e2                	ld	s1,56(sp)
    8000473e:	7942                	ld	s2,48(sp)
    80004740:	79a2                	ld	s3,40(sp)
    80004742:	7a02                	ld	s4,32(sp)
    80004744:	6ae2                	ld	s5,24(sp)
    80004746:	6b42                	ld	s6,16(sp)
    80004748:	6161                	addi	sp,sp,80
    8000474a:	8082                	ret
      if (i == 0)
    8000474c:	fc091ee3          	bnez	s2,80004728 <piperead+0xb8>
        i = -1;
    80004750:	892a                	mv	s2,a0
    80004752:	bfd9                	j	80004728 <piperead+0xb8>

0000000080004754 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004754:	1141                	addi	sp,sp,-16
    80004756:	e422                	sd	s0,8(sp)
    80004758:	0800                	addi	s0,sp,16
    8000475a:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    8000475c:	8905                	andi	a0,a0,1
    8000475e:	050e                	slli	a0,a0,0x3
    perm = PTE_X;
  if (flags & 0x2)
    80004760:	8b89                	andi	a5,a5,2
    80004762:	c399                	beqz	a5,80004768 <flags2perm+0x14>
    perm |= PTE_W;
    80004764:	00456513          	ori	a0,a0,4
  return perm;
}
    80004768:	6422                	ld	s0,8(sp)
    8000476a:	0141                	addi	sp,sp,16
    8000476c:	8082                	ret

000000008000476e <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    8000476e:	df010113          	addi	sp,sp,-528
    80004772:	20113423          	sd	ra,520(sp)
    80004776:	20813023          	sd	s0,512(sp)
    8000477a:	ffa6                	sd	s1,504(sp)
    8000477c:	fbca                	sd	s2,496(sp)
    8000477e:	0c00                	addi	s0,sp,528
    80004780:	892a                	mv	s2,a0
    80004782:	dea43c23          	sd	a0,-520(s0)
    80004786:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000478a:	958fd0ef          	jal	800018e2 <myproc>
    8000478e:	84aa                	mv	s1,a0

  begin_op();
    80004790:	ce4ff0ef          	jal	80003c74 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004794:	854a                	mv	a0,s2
    80004796:	b0aff0ef          	jal	80003aa0 <namei>
    8000479a:	c931                	beqz	a0,800047ee <kexec+0x80>
    8000479c:	f3d2                	sd	s4,480(sp)
    8000479e:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800047a0:	a8bfe0ef          	jal	8000322a <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800047a4:	04000713          	li	a4,64
    800047a8:	4681                	li	a3,0
    800047aa:	e5040613          	addi	a2,s0,-432
    800047ae:	4581                	li	a1,0
    800047b0:	8552                	mv	a0,s4
    800047b2:	e51fe0ef          	jal	80003602 <readi>
    800047b6:	04000793          	li	a5,64
    800047ba:	00f51a63          	bne	a0,a5,800047ce <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    800047be:	e5042703          	lw	a4,-432(s0)
    800047c2:	464c47b7          	lui	a5,0x464c4
    800047c6:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    800047ca:	02f70663          	beq	a4,a5,800047f6 <kexec+0x88>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    800047ce:	8552                	mv	a0,s4
    800047d0:	cadfe0ef          	jal	8000347c <iunlockput>
    end_op();
    800047d4:	d26ff0ef          	jal	80003cfa <end_op>
  }
  return -1;
    800047d8:	557d                	li	a0,-1
    800047da:	7a1e                	ld	s4,480(sp)
}
    800047dc:	20813083          	ld	ra,520(sp)
    800047e0:	20013403          	ld	s0,512(sp)
    800047e4:	74fe                	ld	s1,504(sp)
    800047e6:	795e                	ld	s2,496(sp)
    800047e8:	21010113          	addi	sp,sp,528
    800047ec:	8082                	ret
    end_op();
    800047ee:	d0cff0ef          	jal	80003cfa <end_op>
    return -1;
    800047f2:	557d                	li	a0,-1
    800047f4:	b7e5                	j	800047dc <kexec+0x6e>
    800047f6:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    800047f8:	8526                	mv	a0,s1
    800047fa:	9eafd0ef          	jal	800019e4 <proc_pagetable>
    800047fe:	8b2a                	mv	s6,a0
    80004800:	2c050963          	beqz	a0,80004ad2 <kexec+0x364>
    80004804:	f7ce                	sd	s3,488(sp)
    80004806:	efd6                	sd	s5,472(sp)
    80004808:	e7de                	sd	s7,456(sp)
    8000480a:	e3e2                	sd	s8,448(sp)
    8000480c:	ff66                	sd	s9,440(sp)
    8000480e:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004810:	e7042d03          	lw	s10,-400(s0)
    80004814:	e8845783          	lhu	a5,-376(s0)
    80004818:	12078863          	beqz	a5,80004948 <kexec+0x1da>
    8000481c:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000481e:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004820:	4d81                	li	s11,0
    if (ph.vaddr % PGSIZE != 0)
    80004822:	6c85                	lui	s9,0x1
    80004824:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004828:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    8000482c:	6a85                	lui	s5,0x1
    8000482e:	a085                	j	8000488e <kexec+0x120>
      panic("loadseg: address should exist");
    80004830:	00003517          	auipc	a0,0x3
    80004834:	d9050513          	addi	a0,a0,-624 # 800075c0 <etext+0x5c0>
    80004838:	fb9fb0ef          	jal	800007f0 <panic>
    if (sz - i < PGSIZE)
    8000483c:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    8000483e:	8726                	mv	a4,s1
    80004840:	012c06bb          	addw	a3,s8,s2
    80004844:	4581                	li	a1,0
    80004846:	8552                	mv	a0,s4
    80004848:	dbbfe0ef          	jal	80003602 <readi>
    8000484c:	2501                	sext.w	a0,a0
    8000484e:	24a49863          	bne	s1,a0,80004a9e <kexec+0x330>
  for (i = 0; i < sz; i += PGSIZE) {
    80004852:	012a893b          	addw	s2,s5,s2
    80004856:	03397363          	bgeu	s2,s3,8000487c <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    8000485a:	02091593          	slli	a1,s2,0x20
    8000485e:	9181                	srli	a1,a1,0x20
    80004860:	95de                	add	a1,a1,s7
    80004862:	855a                	mv	a0,s6
    80004864:	f40fc0ef          	jal	80000fa4 <walkaddr>
    80004868:	862a                	mv	a2,a0
    if (pa == 0)
    8000486a:	d179                	beqz	a0,80004830 <kexec+0xc2>
    if (sz - i < PGSIZE)
    8000486c:	412984bb          	subw	s1,s3,s2
    80004870:	0004879b          	sext.w	a5,s1
    80004874:	fcfcf4e3          	bgeu	s9,a5,8000483c <kexec+0xce>
    80004878:	84d6                	mv	s1,s5
    8000487a:	b7c9                	j	8000483c <kexec+0xce>
    sz = sz1;
    8000487c:	e0843903          	ld	s2,-504(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004880:	2d85                	addiw	s11,s11,1
    80004882:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    80004886:	e8845783          	lhu	a5,-376(s0)
    8000488a:	08fdd063          	bge	s11,a5,8000490a <kexec+0x19c>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    8000488e:	2d01                	sext.w	s10,s10
    80004890:	03800713          	li	a4,56
    80004894:	86ea                	mv	a3,s10
    80004896:	e1840613          	addi	a2,s0,-488
    8000489a:	4581                	li	a1,0
    8000489c:	8552                	mv	a0,s4
    8000489e:	d65fe0ef          	jal	80003602 <readi>
    800048a2:	03800793          	li	a5,56
    800048a6:	1cf51463          	bne	a0,a5,80004a6e <kexec+0x300>
    if (ph.type != ELF_PROG_LOAD)
    800048aa:	e1842783          	lw	a5,-488(s0)
    800048ae:	4705                	li	a4,1
    800048b0:	fce798e3          	bne	a5,a4,80004880 <kexec+0x112>
    if (ph.memsz < ph.filesz)
    800048b4:	e4043483          	ld	s1,-448(s0)
    800048b8:	e3843783          	ld	a5,-456(s0)
    800048bc:	1af4ed63          	bltu	s1,a5,80004a76 <kexec+0x308>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    800048c0:	e2843783          	ld	a5,-472(s0)
    800048c4:	94be                	add	s1,s1,a5
    800048c6:	1af4ec63          	bltu	s1,a5,80004a7e <kexec+0x310>
    if (ph.vaddr % PGSIZE != 0)
    800048ca:	df043703          	ld	a4,-528(s0)
    800048ce:	8ff9                	and	a5,a5,a4
    800048d0:	1a079b63          	bnez	a5,80004a86 <kexec+0x318>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    800048d4:	e1c42503          	lw	a0,-484(s0)
    800048d8:	e7dff0ef          	jal	80004754 <flags2perm>
    800048dc:	86aa                	mv	a3,a0
    800048de:	8626                	mv	a2,s1
    800048e0:	85ca                	mv	a1,s2
    800048e2:	855a                	mv	a0,s6
    800048e4:	999fc0ef          	jal	8000127c <uvmalloc>
    800048e8:	e0a43423          	sd	a0,-504(s0)
    800048ec:	1a050163          	beqz	a0,80004a8e <kexec+0x320>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800048f0:	e2843b83          	ld	s7,-472(s0)
    800048f4:	e2042c03          	lw	s8,-480(s0)
    800048f8:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    800048fc:	00098463          	beqz	s3,80004904 <kexec+0x196>
    80004900:	4901                	li	s2,0
    80004902:	bfa1                	j	8000485a <kexec+0xec>
    sz = sz1;
    80004904:	e0843903          	ld	s2,-504(s0)
    80004908:	bfa5                	j	80004880 <kexec+0x112>
    8000490a:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    8000490c:	8552                	mv	a0,s4
    8000490e:	b6ffe0ef          	jal	8000347c <iunlockput>
  end_op();
    80004912:	be8ff0ef          	jal	80003cfa <end_op>
  p = myproc();
    80004916:	fcdfc0ef          	jal	800018e2 <myproc>
    8000491a:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    8000491c:	04853a03          	ld	s4,72(a0)
  sz = PGROUNDUP(sz);
    80004920:	6b85                	lui	s7,0x1
    80004922:	1bfd                	addi	s7,s7,-1 # fff <_entry-0x7ffff001>
    80004924:	9bca                	add	s7,s7,s2
    80004926:	77fd                	lui	a5,0xfffff
    80004928:	00fbfbb3          	and	s7,s7,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    8000492c:	4691                	li	a3,4
    8000492e:	6609                	lui	a2,0x2
    80004930:	965e                	add	a2,a2,s7
    80004932:	85de                	mv	a1,s7
    80004934:	855a                	mv	a0,s6
    80004936:	947fc0ef          	jal	8000127c <uvmalloc>
    8000493a:	e0a43423          	sd	a0,-504(s0)
    8000493e:	e519                	bnez	a0,8000494c <kexec+0x1de>
  if (pagetable)
    80004940:	e1743423          	sd	s7,-504(s0)
    80004944:	4a01                	li	s4,0
    80004946:	aaa9                	j	80004aa0 <kexec+0x332>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004948:	4901                	li	s2,0
    8000494a:	b7c9                	j	8000490c <kexec+0x19e>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    8000494c:	75f9                	lui	a1,0xffffe
    8000494e:	8baa                	mv	s7,a0
    80004950:	95aa                	add	a1,a1,a0
    80004952:	855a                	mv	a0,s6
    80004954:	afffc0ef          	jal	80001452 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004958:	7afd                	lui	s5,0xfffff
    8000495a:	9ade                	add	s5,s5,s7
  for (argc = 0; argv[argc]; argc++) {
    8000495c:	e0043783          	ld	a5,-512(s0)
    80004960:	6388                	ld	a0,0(a5)
    80004962:	c15d                	beqz	a0,80004a08 <kexec+0x29a>
    80004964:	e9040913          	addi	s2,s0,-368
    80004968:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    8000496a:	c9afc0ef          	jal	80000e04 <strlen>
    8000496e:	0015079b          	addiw	a5,a0,1
    80004972:	40fb87b3          	sub	a5,s7,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004976:	ff07fb93          	andi	s7,a5,-16
    if (sp < stackbase)
    8000497a:	115bee63          	bltu	s7,s5,80004a96 <kexec+0x328>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    8000497e:	e0043c83          	ld	s9,-512(s0)
    80004982:	000cbc03          	ld	s8,0(s9)
    80004986:	8562                	mv	a0,s8
    80004988:	c7cfc0ef          	jal	80000e04 <strlen>
    8000498c:	0015071b          	addiw	a4,a0,1
    80004990:	86e2                	mv	a3,s8
    80004992:	865e                	mv	a2,s7
    80004994:	e0843583          	ld	a1,-504(s0)
    80004998:	855a                	mv	a0,s6
    8000499a:	b7ffc0ef          	jal	80001518 <copyout>
    8000499e:	0e054e63          	bltz	a0,80004a9a <kexec+0x32c>
    ustack[argc] = sp;
    800049a2:	01793023          	sd	s7,0(s2)
  for (argc = 0; argv[argc]; argc++) {
    800049a6:	0485                	addi	s1,s1,1
    800049a8:	008c8793          	addi	a5,s9,8
    800049ac:	e0f43023          	sd	a5,-512(s0)
    800049b0:	008cb503          	ld	a0,8(s9)
    800049b4:	0921                	addi	s2,s2,8
    800049b6:	f955                	bnez	a0,8000496a <kexec+0x1fc>
  ustack[argc] = 0;
    800049b8:	00349793          	slli	a5,s1,0x3
    800049bc:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdba78>
    800049c0:	97a2                	add	a5,a5,s0
    800049c2:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    800049c6:	00148713          	addi	a4,s1,1
    800049ca:	070e                	slli	a4,a4,0x3
    800049cc:	40eb8933          	sub	s2,s7,a4
  sp -= sp % 16;
    800049d0:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    800049d4:	e0843583          	ld	a1,-504(s0)
    800049d8:	8bae                	mv	s7,a1
  if (sp < stackbase)
    800049da:	f75963e3          	bltu	s2,s5,80004940 <kexec+0x1d2>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    800049de:	e9040693          	addi	a3,s0,-368
    800049e2:	864a                	mv	a2,s2
    800049e4:	855a                	mv	a0,s6
    800049e6:	b33fc0ef          	jal	80001518 <copyout>
    800049ea:	0e054663          	bltz	a0,80004ad6 <kexec+0x368>
  p->trapframe->a1 = sp;
    800049ee:	0589b783          	ld	a5,88(s3)
    800049f2:	0727bc23          	sd	s2,120(a5)
  for (last = s = path; *s; s++)
    800049f6:	df843783          	ld	a5,-520(s0)
    800049fa:	0007c703          	lbu	a4,0(a5)
    800049fe:	c315                	beqz	a4,80004a22 <kexec+0x2b4>
    80004a00:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004a02:	02f00693          	li	a3,47
    80004a06:	a809                	j	80004a18 <kexec+0x2aa>
  sp = sz;
    80004a08:	e0843b83          	ld	s7,-504(s0)
  for (argc = 0; argv[argc]; argc++) {
    80004a0c:	4481                	li	s1,0
    80004a0e:	b76d                	j	800049b8 <kexec+0x24a>
  for (last = s = path; *s; s++)
    80004a10:	0785                	addi	a5,a5,1
    80004a12:	fff7c703          	lbu	a4,-1(a5)
    80004a16:	c711                	beqz	a4,80004a22 <kexec+0x2b4>
    if (*s == '/')
    80004a18:	fed71ce3          	bne	a4,a3,80004a10 <kexec+0x2a2>
      last = s + 1;
    80004a1c:	def43c23          	sd	a5,-520(s0)
    80004a20:	bfc5                	j	80004a10 <kexec+0x2a2>
  safestrcpy(p->name, last, sizeof(p->name));
    80004a22:	4641                	li	a2,16
    80004a24:	df843583          	ld	a1,-520(s0)
    80004a28:	15898513          	addi	a0,s3,344
    80004a2c:	ba6fc0ef          	jal	80000dd2 <safestrcpy>
  oldpagetable = p->pagetable;
    80004a30:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004a34:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004a38:	e0843783          	ld	a5,-504(s0)
    80004a3c:	04f9b423          	sd	a5,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004a40:	0589b783          	ld	a5,88(s3)
    80004a44:	e6843703          	ld	a4,-408(s0)
    80004a48:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004a4a:	0589b783          	ld	a5,88(s3)
    80004a4e:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004a52:	85d2                	mv	a1,s4
    80004a54:	814fd0ef          	jal	80001a68 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004a58:	0004851b          	sext.w	a0,s1
    80004a5c:	79be                	ld	s3,488(sp)
    80004a5e:	7a1e                	ld	s4,480(sp)
    80004a60:	6afe                	ld	s5,472(sp)
    80004a62:	6b5e                	ld	s6,464(sp)
    80004a64:	6bbe                	ld	s7,456(sp)
    80004a66:	6c1e                	ld	s8,448(sp)
    80004a68:	7cfa                	ld	s9,440(sp)
    80004a6a:	7d5a                	ld	s10,432(sp)
    80004a6c:	bb85                	j	800047dc <kexec+0x6e>
    80004a6e:	e1243423          	sd	s2,-504(s0)
    80004a72:	7dba                	ld	s11,424(sp)
    80004a74:	a035                	j	80004aa0 <kexec+0x332>
    80004a76:	e1243423          	sd	s2,-504(s0)
    80004a7a:	7dba                	ld	s11,424(sp)
    80004a7c:	a015                	j	80004aa0 <kexec+0x332>
    80004a7e:	e1243423          	sd	s2,-504(s0)
    80004a82:	7dba                	ld	s11,424(sp)
    80004a84:	a831                	j	80004aa0 <kexec+0x332>
    80004a86:	e1243423          	sd	s2,-504(s0)
    80004a8a:	7dba                	ld	s11,424(sp)
    80004a8c:	a811                	j	80004aa0 <kexec+0x332>
    80004a8e:	e1243423          	sd	s2,-504(s0)
    80004a92:	7dba                	ld	s11,424(sp)
    80004a94:	a031                	j	80004aa0 <kexec+0x332>
  ip = 0;
    80004a96:	4a01                	li	s4,0
    80004a98:	a021                	j	80004aa0 <kexec+0x332>
    80004a9a:	4a01                	li	s4,0
  if (pagetable)
    80004a9c:	a011                	j	80004aa0 <kexec+0x332>
    80004a9e:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004aa0:	e0843583          	ld	a1,-504(s0)
    80004aa4:	855a                	mv	a0,s6
    80004aa6:	fc3fc0ef          	jal	80001a68 <proc_freepagetable>
  return -1;
    80004aaa:	557d                	li	a0,-1
  if (ip) {
    80004aac:	000a1b63          	bnez	s4,80004ac2 <kexec+0x354>
    80004ab0:	79be                	ld	s3,488(sp)
    80004ab2:	7a1e                	ld	s4,480(sp)
    80004ab4:	6afe                	ld	s5,472(sp)
    80004ab6:	6b5e                	ld	s6,464(sp)
    80004ab8:	6bbe                	ld	s7,456(sp)
    80004aba:	6c1e                	ld	s8,448(sp)
    80004abc:	7cfa                	ld	s9,440(sp)
    80004abe:	7d5a                	ld	s10,432(sp)
    80004ac0:	bb31                	j	800047dc <kexec+0x6e>
    80004ac2:	79be                	ld	s3,488(sp)
    80004ac4:	6afe                	ld	s5,472(sp)
    80004ac6:	6b5e                	ld	s6,464(sp)
    80004ac8:	6bbe                	ld	s7,456(sp)
    80004aca:	6c1e                	ld	s8,448(sp)
    80004acc:	7cfa                	ld	s9,440(sp)
    80004ace:	7d5a                	ld	s10,432(sp)
    80004ad0:	b9fd                	j	800047ce <kexec+0x60>
    80004ad2:	6b5e                	ld	s6,464(sp)
    80004ad4:	b9ed                	j	800047ce <kexec+0x60>
  sz = sz1;
    80004ad6:	e0843b83          	ld	s7,-504(s0)
    80004ada:	b59d                	j	80004940 <kexec+0x1d2>

0000000080004adc <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004adc:	7179                	addi	sp,sp,-48
    80004ade:	f406                	sd	ra,40(sp)
    80004ae0:	f022                	sd	s0,32(sp)
    80004ae2:	ec26                	sd	s1,24(sp)
    80004ae4:	e84a                	sd	s2,16(sp)
    80004ae6:	1800                	addi	s0,sp,48
    80004ae8:	892e                	mv	s2,a1
    80004aea:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004aec:	fdc40593          	addi	a1,s0,-36
    80004af0:	d25fd0ef          	jal	80002814 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004af4:	fdc42703          	lw	a4,-36(s0)
    80004af8:	47bd                	li	a5,15
    80004afa:	02e7e963          	bltu	a5,a4,80004b2c <argfd+0x50>
    80004afe:	de5fc0ef          	jal	800018e2 <myproc>
    80004b02:	fdc42703          	lw	a4,-36(s0)
    80004b06:	01a70793          	addi	a5,a4,26
    80004b0a:	078e                	slli	a5,a5,0x3
    80004b0c:	953e                	add	a0,a0,a5
    80004b0e:	611c                	ld	a5,0(a0)
    80004b10:	c385                	beqz	a5,80004b30 <argfd+0x54>
    return -1;
  if (pfd)
    80004b12:	00090463          	beqz	s2,80004b1a <argfd+0x3e>
    *pfd = fd;
    80004b16:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80004b1a:	4501                	li	a0,0
  if (pf)
    80004b1c:	c091                	beqz	s1,80004b20 <argfd+0x44>
    *pf = f;
    80004b1e:	e09c                	sd	a5,0(s1)
}
    80004b20:	70a2                	ld	ra,40(sp)
    80004b22:	7402                	ld	s0,32(sp)
    80004b24:	64e2                	ld	s1,24(sp)
    80004b26:	6942                	ld	s2,16(sp)
    80004b28:	6145                	addi	sp,sp,48
    80004b2a:	8082                	ret
    return -1;
    80004b2c:	557d                	li	a0,-1
    80004b2e:	bfcd                	j	80004b20 <argfd+0x44>
    80004b30:	557d                	li	a0,-1
    80004b32:	b7fd                	j	80004b20 <argfd+0x44>

0000000080004b34 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004b34:	1101                	addi	sp,sp,-32
    80004b36:	ec06                	sd	ra,24(sp)
    80004b38:	e822                	sd	s0,16(sp)
    80004b3a:	e426                	sd	s1,8(sp)
    80004b3c:	1000                	addi	s0,sp,32
    80004b3e:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004b40:	da3fc0ef          	jal	800018e2 <myproc>
    80004b44:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80004b46:	0d050793          	addi	a5,a0,208
    80004b4a:	4501                	li	a0,0
    80004b4c:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80004b4e:	6398                	ld	a4,0(a5)
    80004b50:	cb19                	beqz	a4,80004b66 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80004b52:	2505                	addiw	a0,a0,1
    80004b54:	07a1                	addi	a5,a5,8
    80004b56:	fed51ce3          	bne	a0,a3,80004b4e <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004b5a:	557d                	li	a0,-1
}
    80004b5c:	60e2                	ld	ra,24(sp)
    80004b5e:	6442                	ld	s0,16(sp)
    80004b60:	64a2                	ld	s1,8(sp)
    80004b62:	6105                	addi	sp,sp,32
    80004b64:	8082                	ret
      p->ofile[fd] = f;
    80004b66:	01a50793          	addi	a5,a0,26
    80004b6a:	078e                	slli	a5,a5,0x3
    80004b6c:	963e                	add	a2,a2,a5
    80004b6e:	e204                	sd	s1,0(a2)
      return fd;
    80004b70:	b7f5                	j	80004b5c <fdalloc+0x28>

0000000080004b72 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80004b72:	715d                	addi	sp,sp,-80
    80004b74:	e486                	sd	ra,72(sp)
    80004b76:	e0a2                	sd	s0,64(sp)
    80004b78:	fc26                	sd	s1,56(sp)
    80004b7a:	f84a                	sd	s2,48(sp)
    80004b7c:	f44e                	sd	s3,40(sp)
    80004b7e:	f052                	sd	s4,32(sp)
    80004b80:	ec56                	sd	s5,24(sp)
    80004b82:	0880                	addi	s0,sp,80
    80004b84:	892e                	mv	s2,a1
    80004b86:	89b2                	mv	s3,a2
    80004b88:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80004b8a:	fb040593          	addi	a1,s0,-80
    80004b8e:	f2dfe0ef          	jal	80003aba <nameiparent>
    80004b92:	8aaa                	mv	s5,a0
    80004b94:	cd45                	beqz	a0,80004c4c <create+0xda>
    return 0;

  ilock(dp);
    80004b96:	e94fe0ef          	jal	8000322a <ilock>

  if (dp->nlink == 0) {
    80004b9a:	04aa9783          	lh	a5,74(s5) # fffffffffffff04a <end+0xffffffff7ffdbb32>
    80004b9e:	cf8d                	beqz	a5,80004bd8 <create+0x66>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80004ba0:	4705                	li	a4,1
    80004ba2:	04e91563          	bne	s2,a4,80004bec <create+0x7a>
    80004ba6:	6721                	lui	a4,0x8
    80004ba8:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80004baa:	02e78c63          	beq	a5,a4,80004be2 <create+0x70>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004bae:	4601                	li	a2,0
    80004bb0:	fb040593          	addi	a1,s0,-80
    80004bb4:	8556                	mv	a0,s5
    80004bb6:	c73fe0ef          	jal	80003828 <dirlookup>
    80004bba:	84aa                	mv	s1,a0
    80004bbc:	e951                	bnez	a0,80004c50 <create+0xde>
      return ip;
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004bbe:	85ca                	mv	a1,s2
    80004bc0:	000aa503          	lw	a0,0(s5)
    80004bc4:	cf6fe0ef          	jal	800030ba <ialloc>
    80004bc8:	84aa                	mv	s1,a0
    80004bca:	0c051e63          	bnez	a0,80004ca6 <create+0x134>
    iunlockput(dp);
    80004bce:	8556                	mv	a0,s5
    80004bd0:	8adfe0ef          	jal	8000347c <iunlockput>
    return 0;
    80004bd4:	4481                	li	s1,0
    80004bd6:	a0a1                	j	80004c1e <create+0xac>
    iunlockput(dp);
    80004bd8:	8556                	mv	a0,s5
    80004bda:	8a3fe0ef          	jal	8000347c <iunlockput>
    return 0;
    80004bde:	4481                	li	s1,0
    80004be0:	a83d                	j	80004c1e <create+0xac>
    iunlockput(dp);
    80004be2:	8556                	mv	a0,s5
    80004be4:	899fe0ef          	jal	8000347c <iunlockput>
    return 0;
    80004be8:	4481                	li	s1,0
    80004bea:	a815                	j	80004c1e <create+0xac>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004bec:	4601                	li	a2,0
    80004bee:	fb040593          	addi	a1,s0,-80
    80004bf2:	8556                	mv	a0,s5
    80004bf4:	c35fe0ef          	jal	80003828 <dirlookup>
    80004bf8:	84aa                	mv	s1,a0
    80004bfa:	c535                	beqz	a0,80004c66 <create+0xf4>
    iunlockput(dp);
    80004bfc:	8556                	mv	a0,s5
    80004bfe:	87ffe0ef          	jal	8000347c <iunlockput>
    ilock(ip);
    80004c02:	8526                	mv	a0,s1
    80004c04:	e26fe0ef          	jal	8000322a <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004c08:	4789                	li	a5,2
    80004c0a:	04f91963          	bne	s2,a5,80004c5c <create+0xea>
    80004c0e:	0444d783          	lhu	a5,68(s1)
    80004c12:	37f9                	addiw	a5,a5,-2
    80004c14:	17c2                	slli	a5,a5,0x30
    80004c16:	93c1                	srli	a5,a5,0x30
    80004c18:	4705                	li	a4,1
    80004c1a:	04f76163          	bltu	a4,a5,80004c5c <create+0xea>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004c1e:	8526                	mv	a0,s1
    80004c20:	60a6                	ld	ra,72(sp)
    80004c22:	6406                	ld	s0,64(sp)
    80004c24:	74e2                	ld	s1,56(sp)
    80004c26:	7942                	ld	s2,48(sp)
    80004c28:	79a2                	ld	s3,40(sp)
    80004c2a:	7a02                	ld	s4,32(sp)
    80004c2c:	6ae2                	ld	s5,24(sp)
    80004c2e:	6161                	addi	sp,sp,80
    80004c30:	8082                	ret
  ip->nlink = 0;
    80004c32:	04049523          	sh	zero,74(s1)
  iupdate(ip);
    80004c36:	8526                	mv	a0,s1
    80004c38:	d3efe0ef          	jal	80003176 <iupdate>
  iunlockput(ip);
    80004c3c:	8526                	mv	a0,s1
    80004c3e:	83ffe0ef          	jal	8000347c <iunlockput>
  iunlockput(dp);
    80004c42:	8556                	mv	a0,s5
    80004c44:	839fe0ef          	jal	8000347c <iunlockput>
  return 0;
    80004c48:	4481                	li	s1,0
    80004c4a:	bfd1                	j	80004c1e <create+0xac>
    return 0;
    80004c4c:	84aa                	mv	s1,a0
    80004c4e:	bfc1                	j	80004c1e <create+0xac>
    iunlockput(dp);
    80004c50:	8556                	mv	a0,s5
    80004c52:	82bfe0ef          	jal	8000347c <iunlockput>
    ilock(ip);
    80004c56:	8526                	mv	a0,s1
    80004c58:	dd2fe0ef          	jal	8000322a <ilock>
    iunlockput(ip);
    80004c5c:	8526                	mv	a0,s1
    80004c5e:	81ffe0ef          	jal	8000347c <iunlockput>
    return 0;
    80004c62:	4481                	li	s1,0
    80004c64:	bf6d                	j	80004c1e <create+0xac>
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004c66:	85ca                	mv	a1,s2
    80004c68:	000aa503          	lw	a0,0(s5)
    80004c6c:	c4efe0ef          	jal	800030ba <ialloc>
    80004c70:	84aa                	mv	s1,a0
    80004c72:	dd31                	beqz	a0,80004bce <create+0x5c>
  ilock(ip);
    80004c74:	8526                	mv	a0,s1
    80004c76:	db4fe0ef          	jal	8000322a <ilock>
  ip->major = major;
    80004c7a:	05349323          	sh	s3,70(s1)
  ip->minor = minor;
    80004c7e:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004c82:	4785                	li	a5,1
    80004c84:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004c88:	8526                	mv	a0,s1
    80004c8a:	cecfe0ef          	jal	80003176 <iupdate>
  if (dirlink(dp, name, ip->inum) < 0)
    80004c8e:	40d0                	lw	a2,4(s1)
    80004c90:	fb040593          	addi	a1,s0,-80
    80004c94:	8556                	mv	a0,s5
    80004c96:	d71fe0ef          	jal	80003a06 <dirlink>
    80004c9a:	f8054ce3          	bltz	a0,80004c32 <create+0xc0>
  iunlockput(dp);
    80004c9e:	8556                	mv	a0,s5
    80004ca0:	fdcfe0ef          	jal	8000347c <iunlockput>
  return ip;
    80004ca4:	bfad                	j	80004c1e <create+0xac>
  ilock(ip);
    80004ca6:	8526                	mv	a0,s1
    80004ca8:	d82fe0ef          	jal	8000322a <ilock>
  ip->major = major;
    80004cac:	05349323          	sh	s3,70(s1)
  ip->minor = minor;
    80004cb0:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004cb4:	4785                	li	a5,1
    80004cb6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004cba:	8526                	mv	a0,s1
    80004cbc:	cbafe0ef          	jal	80003176 <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004cc0:	40d0                	lw	a2,4(s1)
    80004cc2:	00003597          	auipc	a1,0x3
    80004cc6:	92658593          	addi	a1,a1,-1754 # 800075e8 <etext+0x5e8>
    80004cca:	8526                	mv	a0,s1
    80004ccc:	d3bfe0ef          	jal	80003a06 <dirlink>
    80004cd0:	f60541e3          	bltz	a0,80004c32 <create+0xc0>
    80004cd4:	004aa603          	lw	a2,4(s5)
    80004cd8:	00003597          	auipc	a1,0x3
    80004cdc:	90858593          	addi	a1,a1,-1784 # 800075e0 <etext+0x5e0>
    80004ce0:	8526                	mv	a0,s1
    80004ce2:	d25fe0ef          	jal	80003a06 <dirlink>
    80004ce6:	f40546e3          	bltz	a0,80004c32 <create+0xc0>
  if (dirlink(dp, name, ip->inum) < 0)
    80004cea:	40d0                	lw	a2,4(s1)
    80004cec:	fb040593          	addi	a1,s0,-80
    80004cf0:	8556                	mv	a0,s5
    80004cf2:	d15fe0ef          	jal	80003a06 <dirlink>
    80004cf6:	f2054ee3          	bltz	a0,80004c32 <create+0xc0>
    dp->nlink++; // for ".."
    80004cfa:	04aad783          	lhu	a5,74(s5)
    80004cfe:	2785                	addiw	a5,a5,1
    80004d00:	04fa9523          	sh	a5,74(s5)
    iupdate(dp);
    80004d04:	8556                	mv	a0,s5
    80004d06:	c70fe0ef          	jal	80003176 <iupdate>
    80004d0a:	bf51                	j	80004c9e <create+0x12c>

0000000080004d0c <sys_dup>:
{
    80004d0c:	7179                	addi	sp,sp,-48
    80004d0e:	f406                	sd	ra,40(sp)
    80004d10:	f022                	sd	s0,32(sp)
    80004d12:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004d14:	fd840613          	addi	a2,s0,-40
    80004d18:	4581                	li	a1,0
    80004d1a:	4501                	li	a0,0
    80004d1c:	dc1ff0ef          	jal	80004adc <argfd>
    return -1;
    80004d20:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80004d22:	02054363          	bltz	a0,80004d48 <sys_dup+0x3c>
    80004d26:	ec26                	sd	s1,24(sp)
    80004d28:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80004d2a:	fd843903          	ld	s2,-40(s0)
    80004d2e:	854a                	mv	a0,s2
    80004d30:	e05ff0ef          	jal	80004b34 <fdalloc>
    80004d34:	84aa                	mv	s1,a0
    return -1;
    80004d36:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80004d38:	00054d63          	bltz	a0,80004d52 <sys_dup+0x46>
  filedup(f);
    80004d3c:	854a                	mv	a0,s2
    80004d3e:	b9cff0ef          	jal	800040da <filedup>
  return fd;
    80004d42:	87a6                	mv	a5,s1
    80004d44:	64e2                	ld	s1,24(sp)
    80004d46:	6942                	ld	s2,16(sp)
}
    80004d48:	853e                	mv	a0,a5
    80004d4a:	70a2                	ld	ra,40(sp)
    80004d4c:	7402                	ld	s0,32(sp)
    80004d4e:	6145                	addi	sp,sp,48
    80004d50:	8082                	ret
    80004d52:	64e2                	ld	s1,24(sp)
    80004d54:	6942                	ld	s2,16(sp)
    80004d56:	bfcd                	j	80004d48 <sys_dup+0x3c>

0000000080004d58 <sys_read>:
{
    80004d58:	7179                	addi	sp,sp,-48
    80004d5a:	f406                	sd	ra,40(sp)
    80004d5c:	f022                	sd	s0,32(sp)
    80004d5e:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004d60:	fd840593          	addi	a1,s0,-40
    80004d64:	4505                	li	a0,1
    80004d66:	acbfd0ef          	jal	80002830 <argaddr>
  argint(2, &n);
    80004d6a:	fe440593          	addi	a1,s0,-28
    80004d6e:	4509                	li	a0,2
    80004d70:	aa5fd0ef          	jal	80002814 <argint>
  if (argfd(0, 0, &f) < 0)
    80004d74:	fe840613          	addi	a2,s0,-24
    80004d78:	4581                	li	a1,0
    80004d7a:	4501                	li	a0,0
    80004d7c:	d61ff0ef          	jal	80004adc <argfd>
    80004d80:	87aa                	mv	a5,a0
    return -1;
    80004d82:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004d84:	0007ca63          	bltz	a5,80004d98 <sys_read+0x40>
  return fileread(f, p, n);
    80004d88:	fe442603          	lw	a2,-28(s0)
    80004d8c:	fd843583          	ld	a1,-40(s0)
    80004d90:	fe843503          	ld	a0,-24(s0)
    80004d94:	cbcff0ef          	jal	80004250 <fileread>
}
    80004d98:	70a2                	ld	ra,40(sp)
    80004d9a:	7402                	ld	s0,32(sp)
    80004d9c:	6145                	addi	sp,sp,48
    80004d9e:	8082                	ret

0000000080004da0 <sys_write>:
{
    80004da0:	7179                	addi	sp,sp,-48
    80004da2:	f406                	sd	ra,40(sp)
    80004da4:	f022                	sd	s0,32(sp)
    80004da6:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004da8:	fd840593          	addi	a1,s0,-40
    80004dac:	4505                	li	a0,1
    80004dae:	a83fd0ef          	jal	80002830 <argaddr>
  argint(2, &n);
    80004db2:	fe440593          	addi	a1,s0,-28
    80004db6:	4509                	li	a0,2
    80004db8:	a5dfd0ef          	jal	80002814 <argint>
  if (argfd(0, 0, &f) < 0)
    80004dbc:	fe840613          	addi	a2,s0,-24
    80004dc0:	4581                	li	a1,0
    80004dc2:	4501                	li	a0,0
    80004dc4:	d19ff0ef          	jal	80004adc <argfd>
    80004dc8:	87aa                	mv	a5,a0
    return -1;
    80004dca:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004dcc:	0007ca63          	bltz	a5,80004de0 <sys_write+0x40>
  return filewrite(f, p, n);
    80004dd0:	fe442603          	lw	a2,-28(s0)
    80004dd4:	fd843583          	ld	a1,-40(s0)
    80004dd8:	fe843503          	ld	a0,-24(s0)
    80004ddc:	d3eff0ef          	jal	8000431a <filewrite>
}
    80004de0:	70a2                	ld	ra,40(sp)
    80004de2:	7402                	ld	s0,32(sp)
    80004de4:	6145                	addi	sp,sp,48
    80004de6:	8082                	ret

0000000080004de8 <sys_close>:
{
    80004de8:	1101                	addi	sp,sp,-32
    80004dea:	ec06                	sd	ra,24(sp)
    80004dec:	e822                	sd	s0,16(sp)
    80004dee:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    80004df0:	fe040613          	addi	a2,s0,-32
    80004df4:	fec40593          	addi	a1,s0,-20
    80004df8:	4501                	li	a0,0
    80004dfa:	ce3ff0ef          	jal	80004adc <argfd>
    return -1;
    80004dfe:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    80004e00:	02054063          	bltz	a0,80004e20 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004e04:	adffc0ef          	jal	800018e2 <myproc>
    80004e08:	fec42783          	lw	a5,-20(s0)
    80004e0c:	07e9                	addi	a5,a5,26
    80004e0e:	078e                	slli	a5,a5,0x3
    80004e10:	953e                	add	a0,a0,a5
    80004e12:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004e16:	fe043503          	ld	a0,-32(s0)
    80004e1a:	b06ff0ef          	jal	80004120 <fileclose>
  return 0;
    80004e1e:	4781                	li	a5,0
}
    80004e20:	853e                	mv	a0,a5
    80004e22:	60e2                	ld	ra,24(sp)
    80004e24:	6442                	ld	s0,16(sp)
    80004e26:	6105                	addi	sp,sp,32
    80004e28:	8082                	ret

0000000080004e2a <sys_fstat>:
{
    80004e2a:	1101                	addi	sp,sp,-32
    80004e2c:	ec06                	sd	ra,24(sp)
    80004e2e:	e822                	sd	s0,16(sp)
    80004e30:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004e32:	fe040593          	addi	a1,s0,-32
    80004e36:	4505                	li	a0,1
    80004e38:	9f9fd0ef          	jal	80002830 <argaddr>
  if (argfd(0, 0, &f) < 0)
    80004e3c:	fe840613          	addi	a2,s0,-24
    80004e40:	4581                	li	a1,0
    80004e42:	4501                	li	a0,0
    80004e44:	c99ff0ef          	jal	80004adc <argfd>
    80004e48:	87aa                	mv	a5,a0
    return -1;
    80004e4a:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004e4c:	0007c863          	bltz	a5,80004e5c <sys_fstat+0x32>
  return filestat(f, st);
    80004e50:	fe043583          	ld	a1,-32(s0)
    80004e54:	fe843503          	ld	a0,-24(s0)
    80004e58:	b8aff0ef          	jal	800041e2 <filestat>
}
    80004e5c:	60e2                	ld	ra,24(sp)
    80004e5e:	6442                	ld	s0,16(sp)
    80004e60:	6105                	addi	sp,sp,32
    80004e62:	8082                	ret

0000000080004e64 <sys_link>:
{
    80004e64:	7169                	addi	sp,sp,-304
    80004e66:	f606                	sd	ra,296(sp)
    80004e68:	f222                	sd	s0,288(sp)
    80004e6a:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004e6c:	08000613          	li	a2,128
    80004e70:	ed040593          	addi	a1,s0,-304
    80004e74:	4501                	li	a0,0
    80004e76:	9d7fd0ef          	jal	8000284c <argstr>
    return -1;
    80004e7a:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004e7c:	10054163          	bltz	a0,80004f7e <sys_link+0x11a>
    80004e80:	08000613          	li	a2,128
    80004e84:	f5040593          	addi	a1,s0,-176
    80004e88:	4505                	li	a0,1
    80004e8a:	9c3fd0ef          	jal	8000284c <argstr>
    return -1;
    80004e8e:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004e90:	0e054763          	bltz	a0,80004f7e <sys_link+0x11a>
    80004e94:	ee26                	sd	s1,280(sp)
  begin_op();
    80004e96:	ddffe0ef          	jal	80003c74 <begin_op>
  if ((ip = namei(old)) == 0) {
    80004e9a:	ed040513          	addi	a0,s0,-304
    80004e9e:	c03fe0ef          	jal	80003aa0 <namei>
    80004ea2:	84aa                	mv	s1,a0
    80004ea4:	cd35                	beqz	a0,80004f20 <sys_link+0xbc>
  ilock(ip);
    80004ea6:	b84fe0ef          	jal	8000322a <ilock>
  if (ip->type == T_DIR) {
    80004eaa:	04449703          	lh	a4,68(s1)
    80004eae:	4785                	li	a5,1
    80004eb0:	06f70d63          	beq	a4,a5,80004f2a <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80004eb4:	04a49783          	lh	a5,74(s1)
    80004eb8:	6721                	lui	a4,0x8
    80004eba:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80004ebc:	06e78f63          	beq	a5,a4,80004f3a <sys_link+0xd6>
    80004ec0:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004ec2:	2785                	addiw	a5,a5,1
    80004ec4:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004ec8:	8526                	mv	a0,s1
    80004eca:	aacfe0ef          	jal	80003176 <iupdate>
  iunlock(ip);
    80004ece:	8526                	mv	a0,s1
    80004ed0:	c08fe0ef          	jal	800032d8 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80004ed4:	fd040593          	addi	a1,s0,-48
    80004ed8:	f5040513          	addi	a0,s0,-176
    80004edc:	bdffe0ef          	jal	80003aba <nameiparent>
    80004ee0:	892a                	mv	s2,a0
    80004ee2:	c93d                	beqz	a0,80004f58 <sys_link+0xf4>
  ilock(dp);
    80004ee4:	b46fe0ef          	jal	8000322a <ilock>
  if (dp->nlink == 0) {
    80004ee8:	04a91783          	lh	a5,74(s2)
    80004eec:	cfb9                	beqz	a5,80004f4a <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80004eee:	00092703          	lw	a4,0(s2)
    80004ef2:	409c                	lw	a5,0(s1)
    80004ef4:	04f71f63          	bne	a4,a5,80004f52 <sys_link+0xee>
    80004ef8:	40d0                	lw	a2,4(s1)
    80004efa:	fd040593          	addi	a1,s0,-48
    80004efe:	854a                	mv	a0,s2
    80004f00:	b07fe0ef          	jal	80003a06 <dirlink>
    80004f04:	04054763          	bltz	a0,80004f52 <sys_link+0xee>
  iunlockput(dp);
    80004f08:	854a                	mv	a0,s2
    80004f0a:	d72fe0ef          	jal	8000347c <iunlockput>
  iput(ip);
    80004f0e:	8526                	mv	a0,s1
    80004f10:	c9cfe0ef          	jal	800033ac <iput>
  end_op();
    80004f14:	de7fe0ef          	jal	80003cfa <end_op>
  return 0;
    80004f18:	4781                	li	a5,0
    80004f1a:	64f2                	ld	s1,280(sp)
    80004f1c:	6952                	ld	s2,272(sp)
    80004f1e:	a085                	j	80004f7e <sys_link+0x11a>
    end_op();
    80004f20:	ddbfe0ef          	jal	80003cfa <end_op>
    return -1;
    80004f24:	57fd                	li	a5,-1
    80004f26:	64f2                	ld	s1,280(sp)
    80004f28:	a899                	j	80004f7e <sys_link+0x11a>
    iunlockput(ip);
    80004f2a:	8526                	mv	a0,s1
    80004f2c:	d50fe0ef          	jal	8000347c <iunlockput>
    end_op();
    80004f30:	dcbfe0ef          	jal	80003cfa <end_op>
    return -1;
    80004f34:	57fd                	li	a5,-1
    80004f36:	64f2                	ld	s1,280(sp)
    80004f38:	a099                	j	80004f7e <sys_link+0x11a>
    iunlockput(ip);
    80004f3a:	8526                	mv	a0,s1
    80004f3c:	d40fe0ef          	jal	8000347c <iunlockput>
    end_op();
    80004f40:	dbbfe0ef          	jal	80003cfa <end_op>
    return -1;
    80004f44:	57fd                	li	a5,-1
    80004f46:	64f2                	ld	s1,280(sp)
    80004f48:	a81d                	j	80004f7e <sys_link+0x11a>
    iunlockput(dp);
    80004f4a:	854a                	mv	a0,s2
    80004f4c:	d30fe0ef          	jal	8000347c <iunlockput>
    goto bad;
    80004f50:	a021                	j	80004f58 <sys_link+0xf4>
    iunlockput(dp);
    80004f52:	854a                	mv	a0,s2
    80004f54:	d28fe0ef          	jal	8000347c <iunlockput>
  ilock(ip);
    80004f58:	8526                	mv	a0,s1
    80004f5a:	ad0fe0ef          	jal	8000322a <ilock>
  ip->nlink--;
    80004f5e:	04a4d783          	lhu	a5,74(s1)
    80004f62:	37fd                	addiw	a5,a5,-1
    80004f64:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004f68:	8526                	mv	a0,s1
    80004f6a:	a0cfe0ef          	jal	80003176 <iupdate>
  iunlockput(ip);
    80004f6e:	8526                	mv	a0,s1
    80004f70:	d0cfe0ef          	jal	8000347c <iunlockput>
  end_op();
    80004f74:	d87fe0ef          	jal	80003cfa <end_op>
  return -1;
    80004f78:	57fd                	li	a5,-1
    80004f7a:	64f2                	ld	s1,280(sp)
    80004f7c:	6952                	ld	s2,272(sp)
}
    80004f7e:	853e                	mv	a0,a5
    80004f80:	70b2                	ld	ra,296(sp)
    80004f82:	7412                	ld	s0,288(sp)
    80004f84:	6155                	addi	sp,sp,304
    80004f86:	8082                	ret

0000000080004f88 <sys_unlink>:
{
    80004f88:	7151                	addi	sp,sp,-240
    80004f8a:	f586                	sd	ra,232(sp)
    80004f8c:	f1a2                	sd	s0,224(sp)
    80004f8e:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80004f90:	08000613          	li	a2,128
    80004f94:	f3040593          	addi	a1,s0,-208
    80004f98:	4501                	li	a0,0
    80004f9a:	8b3fd0ef          	jal	8000284c <argstr>
    80004f9e:	16054063          	bltz	a0,800050fe <sys_unlink+0x176>
    80004fa2:	eda6                	sd	s1,216(sp)
  begin_op();
    80004fa4:	cd1fe0ef          	jal	80003c74 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80004fa8:	fb040593          	addi	a1,s0,-80
    80004fac:	f3040513          	addi	a0,s0,-208
    80004fb0:	b0bfe0ef          	jal	80003aba <nameiparent>
    80004fb4:	84aa                	mv	s1,a0
    80004fb6:	c945                	beqz	a0,80005066 <sys_unlink+0xde>
  ilock(dp);
    80004fb8:	a72fe0ef          	jal	8000322a <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004fbc:	00002597          	auipc	a1,0x2
    80004fc0:	62c58593          	addi	a1,a1,1580 # 800075e8 <etext+0x5e8>
    80004fc4:	fb040513          	addi	a0,s0,-80
    80004fc8:	84bfe0ef          	jal	80003812 <namecmp>
    80004fcc:	10050e63          	beqz	a0,800050e8 <sys_unlink+0x160>
    80004fd0:	00002597          	auipc	a1,0x2
    80004fd4:	61058593          	addi	a1,a1,1552 # 800075e0 <etext+0x5e0>
    80004fd8:	fb040513          	addi	a0,s0,-80
    80004fdc:	837fe0ef          	jal	80003812 <namecmp>
    80004fe0:	10050463          	beqz	a0,800050e8 <sys_unlink+0x160>
    80004fe4:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80004fe6:	f2c40613          	addi	a2,s0,-212
    80004fea:	fb040593          	addi	a1,s0,-80
    80004fee:	8526                	mv	a0,s1
    80004ff0:	839fe0ef          	jal	80003828 <dirlookup>
    80004ff4:	892a                	mv	s2,a0
    80004ff6:	0e050863          	beqz	a0,800050e6 <sys_unlink+0x15e>
  ilock(ip);
    80004ffa:	a30fe0ef          	jal	8000322a <ilock>
  if (ip->nlink < 1)
    80004ffe:	04a91783          	lh	a5,74(s2)
    80005002:	06f05763          	blez	a5,80005070 <sys_unlink+0xe8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005006:	04491703          	lh	a4,68(s2)
    8000500a:	4785                	li	a5,1
    8000500c:	06f70963          	beq	a4,a5,8000507e <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80005010:	4641                	li	a2,16
    80005012:	4581                	li	a1,0
    80005014:	fc040513          	addi	a0,s0,-64
    80005018:	c7dfb0ef          	jal	80000c94 <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000501c:	4741                	li	a4,16
    8000501e:	f2c42683          	lw	a3,-212(s0)
    80005022:	fc040613          	addi	a2,s0,-64
    80005026:	4581                	li	a1,0
    80005028:	8526                	mv	a0,s1
    8000502a:	ed4fe0ef          	jal	800036fe <writei>
    8000502e:	47c1                	li	a5,16
    80005030:	08f51b63          	bne	a0,a5,800050c6 <sys_unlink+0x13e>
  if (ip->type == T_DIR) {
    80005034:	04491703          	lh	a4,68(s2)
    80005038:	4785                	li	a5,1
    8000503a:	08f70d63          	beq	a4,a5,800050d4 <sys_unlink+0x14c>
  iunlockput(dp);
    8000503e:	8526                	mv	a0,s1
    80005040:	c3cfe0ef          	jal	8000347c <iunlockput>
  ip->nlink--;
    80005044:	04a95783          	lhu	a5,74(s2)
    80005048:	37fd                	addiw	a5,a5,-1
    8000504a:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000504e:	854a                	mv	a0,s2
    80005050:	926fe0ef          	jal	80003176 <iupdate>
  iunlockput(ip);
    80005054:	854a                	mv	a0,s2
    80005056:	c26fe0ef          	jal	8000347c <iunlockput>
  end_op();
    8000505a:	ca1fe0ef          	jal	80003cfa <end_op>
  return 0;
    8000505e:	4501                	li	a0,0
    80005060:	64ee                	ld	s1,216(sp)
    80005062:	694e                	ld	s2,208(sp)
    80005064:	a849                	j	800050f6 <sys_unlink+0x16e>
    end_op();
    80005066:	c95fe0ef          	jal	80003cfa <end_op>
    return -1;
    8000506a:	557d                	li	a0,-1
    8000506c:	64ee                	ld	s1,216(sp)
    8000506e:	a061                	j	800050f6 <sys_unlink+0x16e>
    80005070:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005072:	00002517          	auipc	a0,0x2
    80005076:	57e50513          	addi	a0,a0,1406 # 800075f0 <etext+0x5f0>
    8000507a:	f76fb0ef          	jal	800007f0 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000507e:	04c92703          	lw	a4,76(s2)
    80005082:	02000793          	li	a5,32
    80005086:	f8e7f5e3          	bgeu	a5,a4,80005010 <sys_unlink+0x88>
    8000508a:	e5ce                	sd	s3,200(sp)
    8000508c:	02000993          	li	s3,32
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005090:	4741                	li	a4,16
    80005092:	86ce                	mv	a3,s3
    80005094:	f1840613          	addi	a2,s0,-232
    80005098:	4581                	li	a1,0
    8000509a:	854a                	mv	a0,s2
    8000509c:	d66fe0ef          	jal	80003602 <readi>
    800050a0:	47c1                	li	a5,16
    800050a2:	00f51c63          	bne	a0,a5,800050ba <sys_unlink+0x132>
    if (de.inum != 0)
    800050a6:	f1845783          	lhu	a5,-232(s0)
    800050aa:	efa1                	bnez	a5,80005102 <sys_unlink+0x17a>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800050ac:	29c1                	addiw	s3,s3,16
    800050ae:	04c92783          	lw	a5,76(s2)
    800050b2:	fcf9efe3          	bltu	s3,a5,80005090 <sys_unlink+0x108>
    800050b6:	69ae                	ld	s3,200(sp)
    800050b8:	bfa1                	j	80005010 <sys_unlink+0x88>
      panic("isdirempty: readi");
    800050ba:	00002517          	auipc	a0,0x2
    800050be:	54e50513          	addi	a0,a0,1358 # 80007608 <etext+0x608>
    800050c2:	f2efb0ef          	jal	800007f0 <panic>
    800050c6:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    800050c8:	00002517          	auipc	a0,0x2
    800050cc:	55850513          	addi	a0,a0,1368 # 80007620 <etext+0x620>
    800050d0:	f20fb0ef          	jal	800007f0 <panic>
    dp->nlink--;
    800050d4:	04a4d783          	lhu	a5,74(s1)
    800050d8:	37fd                	addiw	a5,a5,-1
    800050da:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800050de:	8526                	mv	a0,s1
    800050e0:	896fe0ef          	jal	80003176 <iupdate>
    800050e4:	bfa9                	j	8000503e <sys_unlink+0xb6>
    800050e6:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800050e8:	8526                	mv	a0,s1
    800050ea:	b92fe0ef          	jal	8000347c <iunlockput>
  end_op();
    800050ee:	c0dfe0ef          	jal	80003cfa <end_op>
  return -1;
    800050f2:	557d                	li	a0,-1
    800050f4:	64ee                	ld	s1,216(sp)
}
    800050f6:	70ae                	ld	ra,232(sp)
    800050f8:	740e                	ld	s0,224(sp)
    800050fa:	616d                	addi	sp,sp,240
    800050fc:	8082                	ret
    return -1;
    800050fe:	557d                	li	a0,-1
    80005100:	bfdd                	j	800050f6 <sys_unlink+0x16e>
    iunlockput(ip);
    80005102:	854a                	mv	a0,s2
    80005104:	b78fe0ef          	jal	8000347c <iunlockput>
    goto bad;
    80005108:	694e                	ld	s2,208(sp)
    8000510a:	69ae                	ld	s3,200(sp)
    8000510c:	bff1                	j	800050e8 <sys_unlink+0x160>

000000008000510e <sys_open>:

uint64
sys_open(void)
{
    8000510e:	7131                	addi	sp,sp,-192
    80005110:	fd06                	sd	ra,184(sp)
    80005112:	f922                	sd	s0,176(sp)
    80005114:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005116:	f4c40593          	addi	a1,s0,-180
    8000511a:	4505                	li	a0,1
    8000511c:	ef8fd0ef          	jal	80002814 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005120:	08000613          	li	a2,128
    80005124:	f5040593          	addi	a1,s0,-176
    80005128:	4501                	li	a0,0
    8000512a:	f22fd0ef          	jal	8000284c <argstr>
    8000512e:	87aa                	mv	a5,a0
    return -1;
    80005130:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005132:	0a07c263          	bltz	a5,800051d6 <sys_open+0xc8>
    80005136:	f526                	sd	s1,168(sp)

  begin_op();
    80005138:	b3dfe0ef          	jal	80003c74 <begin_op>

  if (omode & O_CREATE) {
    8000513c:	f4c42783          	lw	a5,-180(s0)
    80005140:	2007f793          	andi	a5,a5,512
    80005144:	c3d5                	beqz	a5,800051e8 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80005146:	4681                	li	a3,0
    80005148:	4601                	li	a2,0
    8000514a:	4589                	li	a1,2
    8000514c:	f5040513          	addi	a0,s0,-176
    80005150:	a23ff0ef          	jal	80004b72 <create>
    80005154:	84aa                	mv	s1,a0
    if (ip == 0) {
    80005156:	c541                	beqz	a0,800051de <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005158:	04449703          	lh	a4,68(s1)
    8000515c:	478d                	li	a5,3
    8000515e:	00f71763          	bne	a4,a5,8000516c <sys_open+0x5e>
    80005162:	0464d703          	lhu	a4,70(s1)
    80005166:	47a5                	li	a5,9
    80005168:	0ae7ed63          	bltu	a5,a4,80005222 <sys_open+0x114>
    8000516c:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    8000516e:	f0ffe0ef          	jal	8000407c <filealloc>
    80005172:	892a                	mv	s2,a0
    80005174:	c179                	beqz	a0,8000523a <sys_open+0x12c>
    80005176:	ed4e                	sd	s3,152(sp)
    80005178:	9bdff0ef          	jal	80004b34 <fdalloc>
    8000517c:	89aa                	mv	s3,a0
    8000517e:	0a054a63          	bltz	a0,80005232 <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005182:	04449703          	lh	a4,68(s1)
    80005186:	478d                	li	a5,3
    80005188:	0cf70263          	beq	a4,a5,8000524c <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000518c:	4789                	li	a5,2
    8000518e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005192:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005196:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000519a:	f4c42783          	lw	a5,-180(s0)
    8000519e:	0017c713          	xori	a4,a5,1
    800051a2:	8b05                	andi	a4,a4,1
    800051a4:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800051a8:	0037f713          	andi	a4,a5,3
    800051ac:	00e03733          	snez	a4,a4
    800051b0:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    800051b4:	4007f793          	andi	a5,a5,1024
    800051b8:	c791                	beqz	a5,800051c4 <sys_open+0xb6>
    800051ba:	04449703          	lh	a4,68(s1)
    800051be:	4789                	li	a5,2
    800051c0:	08f70d63          	beq	a4,a5,8000525a <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800051c4:	8526                	mv	a0,s1
    800051c6:	912fe0ef          	jal	800032d8 <iunlock>
  end_op();
    800051ca:	b31fe0ef          	jal	80003cfa <end_op>

  return fd;
    800051ce:	854e                	mv	a0,s3
    800051d0:	74aa                	ld	s1,168(sp)
    800051d2:	790a                	ld	s2,160(sp)
    800051d4:	69ea                	ld	s3,152(sp)
}
    800051d6:	70ea                	ld	ra,184(sp)
    800051d8:	744a                	ld	s0,176(sp)
    800051da:	6129                	addi	sp,sp,192
    800051dc:	8082                	ret
      end_op();
    800051de:	b1dfe0ef          	jal	80003cfa <end_op>
      return -1;
    800051e2:	557d                	li	a0,-1
    800051e4:	74aa                	ld	s1,168(sp)
    800051e6:	bfc5                	j	800051d6 <sys_open+0xc8>
    if ((ip = namei(path)) == 0) {
    800051e8:	f5040513          	addi	a0,s0,-176
    800051ec:	8b5fe0ef          	jal	80003aa0 <namei>
    800051f0:	84aa                	mv	s1,a0
    800051f2:	c11d                	beqz	a0,80005218 <sys_open+0x10a>
    ilock(ip);
    800051f4:	836fe0ef          	jal	8000322a <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800051f8:	04449703          	lh	a4,68(s1)
    800051fc:	4785                	li	a5,1
    800051fe:	f4f71de3          	bne	a4,a5,80005158 <sys_open+0x4a>
    80005202:	f4c42783          	lw	a5,-180(s0)
    80005206:	d3bd                	beqz	a5,8000516c <sys_open+0x5e>
      iunlockput(ip);
    80005208:	8526                	mv	a0,s1
    8000520a:	a72fe0ef          	jal	8000347c <iunlockput>
      end_op();
    8000520e:	aedfe0ef          	jal	80003cfa <end_op>
      return -1;
    80005212:	557d                	li	a0,-1
    80005214:	74aa                	ld	s1,168(sp)
    80005216:	b7c1                	j	800051d6 <sys_open+0xc8>
      end_op();
    80005218:	ae3fe0ef          	jal	80003cfa <end_op>
      return -1;
    8000521c:	557d                	li	a0,-1
    8000521e:	74aa                	ld	s1,168(sp)
    80005220:	bf5d                	j	800051d6 <sys_open+0xc8>
    iunlockput(ip);
    80005222:	8526                	mv	a0,s1
    80005224:	a58fe0ef          	jal	8000347c <iunlockput>
    end_op();
    80005228:	ad3fe0ef          	jal	80003cfa <end_op>
    return -1;
    8000522c:	557d                	li	a0,-1
    8000522e:	74aa                	ld	s1,168(sp)
    80005230:	b75d                	j	800051d6 <sys_open+0xc8>
      fileclose(f);
    80005232:	854a                	mv	a0,s2
    80005234:	eedfe0ef          	jal	80004120 <fileclose>
    80005238:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000523a:	8526                	mv	a0,s1
    8000523c:	a40fe0ef          	jal	8000347c <iunlockput>
    end_op();
    80005240:	abbfe0ef          	jal	80003cfa <end_op>
    return -1;
    80005244:	557d                	li	a0,-1
    80005246:	74aa                	ld	s1,168(sp)
    80005248:	790a                	ld	s2,160(sp)
    8000524a:	b771                	j	800051d6 <sys_open+0xc8>
    f->type = FD_DEVICE;
    8000524c:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005250:	04649783          	lh	a5,70(s1)
    80005254:	02f91223          	sh	a5,36(s2)
    80005258:	bf3d                	j	80005196 <sys_open+0x88>
    itrunc(ip);
    8000525a:	8526                	mv	a0,s1
    8000525c:	8bcfe0ef          	jal	80003318 <itrunc>
    80005260:	b795                	j	800051c4 <sys_open+0xb6>

0000000080005262 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005262:	7175                	addi	sp,sp,-144
    80005264:	e506                	sd	ra,136(sp)
    80005266:	e122                	sd	s0,128(sp)
    80005268:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000526a:	a0bfe0ef          	jal	80003c74 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    8000526e:	08000613          	li	a2,128
    80005272:	f7040593          	addi	a1,s0,-144
    80005276:	4501                	li	a0,0
    80005278:	dd4fd0ef          	jal	8000284c <argstr>
    8000527c:	02054363          	bltz	a0,800052a2 <sys_mkdir+0x40>
    80005280:	4681                	li	a3,0
    80005282:	4601                	li	a2,0
    80005284:	4585                	li	a1,1
    80005286:	f7040513          	addi	a0,s0,-144
    8000528a:	8e9ff0ef          	jal	80004b72 <create>
    8000528e:	c911                	beqz	a0,800052a2 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005290:	9ecfe0ef          	jal	8000347c <iunlockput>
  end_op();
    80005294:	a67fe0ef          	jal	80003cfa <end_op>
  return 0;
    80005298:	4501                	li	a0,0
}
    8000529a:	60aa                	ld	ra,136(sp)
    8000529c:	640a                	ld	s0,128(sp)
    8000529e:	6149                	addi	sp,sp,144
    800052a0:	8082                	ret
    end_op();
    800052a2:	a59fe0ef          	jal	80003cfa <end_op>
    return -1;
    800052a6:	557d                	li	a0,-1
    800052a8:	bfcd                	j	8000529a <sys_mkdir+0x38>

00000000800052aa <sys_mknod>:

uint64
sys_mknod(void)
{
    800052aa:	7135                	addi	sp,sp,-160
    800052ac:	ed06                	sd	ra,152(sp)
    800052ae:	e922                	sd	s0,144(sp)
    800052b0:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800052b2:	9c3fe0ef          	jal	80003c74 <begin_op>
  argint(1, &major);
    800052b6:	f6c40593          	addi	a1,s0,-148
    800052ba:	4505                	li	a0,1
    800052bc:	d58fd0ef          	jal	80002814 <argint>
  argint(2, &minor);
    800052c0:	f6840593          	addi	a1,s0,-152
    800052c4:	4509                	li	a0,2
    800052c6:	d4efd0ef          	jal	80002814 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800052ca:	08000613          	li	a2,128
    800052ce:	f7040593          	addi	a1,s0,-144
    800052d2:	4501                	li	a0,0
    800052d4:	d78fd0ef          	jal	8000284c <argstr>
    800052d8:	02054563          	bltz	a0,80005302 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800052dc:	f6841683          	lh	a3,-152(s0)
    800052e0:	f6c41603          	lh	a2,-148(s0)
    800052e4:	458d                	li	a1,3
    800052e6:	f7040513          	addi	a0,s0,-144
    800052ea:	889ff0ef          	jal	80004b72 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800052ee:	c911                	beqz	a0,80005302 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800052f0:	98cfe0ef          	jal	8000347c <iunlockput>
  end_op();
    800052f4:	a07fe0ef          	jal	80003cfa <end_op>
  return 0;
    800052f8:	4501                	li	a0,0
}
    800052fa:	60ea                	ld	ra,152(sp)
    800052fc:	644a                	ld	s0,144(sp)
    800052fe:	610d                	addi	sp,sp,160
    80005300:	8082                	ret
    end_op();
    80005302:	9f9fe0ef          	jal	80003cfa <end_op>
    return -1;
    80005306:	557d                	li	a0,-1
    80005308:	bfcd                	j	800052fa <sys_mknod+0x50>

000000008000530a <sys_chdir>:

uint64
sys_chdir(void)
{
    8000530a:	7135                	addi	sp,sp,-160
    8000530c:	ed06                	sd	ra,152(sp)
    8000530e:	e922                	sd	s0,144(sp)
    80005310:	e14a                	sd	s2,128(sp)
    80005312:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005314:	dcefc0ef          	jal	800018e2 <myproc>
    80005318:	892a                	mv	s2,a0

  begin_op();
    8000531a:	95bfe0ef          	jal	80003c74 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    8000531e:	08000613          	li	a2,128
    80005322:	f6040593          	addi	a1,s0,-160
    80005326:	4501                	li	a0,0
    80005328:	d24fd0ef          	jal	8000284c <argstr>
    8000532c:	04054363          	bltz	a0,80005372 <sys_chdir+0x68>
    80005330:	e526                	sd	s1,136(sp)
    80005332:	f6040513          	addi	a0,s0,-160
    80005336:	f6afe0ef          	jal	80003aa0 <namei>
    8000533a:	84aa                	mv	s1,a0
    8000533c:	c915                	beqz	a0,80005370 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000533e:	eedfd0ef          	jal	8000322a <ilock>
  if (ip->type != T_DIR) {
    80005342:	04449703          	lh	a4,68(s1)
    80005346:	4785                	li	a5,1
    80005348:	02f71963          	bne	a4,a5,8000537a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000534c:	8526                	mv	a0,s1
    8000534e:	f8bfd0ef          	jal	800032d8 <iunlock>
  iput(p->cwd);
    80005352:	15093503          	ld	a0,336(s2)
    80005356:	856fe0ef          	jal	800033ac <iput>
  end_op();
    8000535a:	9a1fe0ef          	jal	80003cfa <end_op>
  p->cwd = ip;
    8000535e:	14993823          	sd	s1,336(s2)
  return 0;
    80005362:	4501                	li	a0,0
    80005364:	64aa                	ld	s1,136(sp)
}
    80005366:	60ea                	ld	ra,152(sp)
    80005368:	644a                	ld	s0,144(sp)
    8000536a:	690a                	ld	s2,128(sp)
    8000536c:	610d                	addi	sp,sp,160
    8000536e:	8082                	ret
    80005370:	64aa                	ld	s1,136(sp)
    end_op();
    80005372:	989fe0ef          	jal	80003cfa <end_op>
    return -1;
    80005376:	557d                	li	a0,-1
    80005378:	b7fd                	j	80005366 <sys_chdir+0x5c>
    iunlockput(ip);
    8000537a:	8526                	mv	a0,s1
    8000537c:	900fe0ef          	jal	8000347c <iunlockput>
    end_op();
    80005380:	97bfe0ef          	jal	80003cfa <end_op>
    return -1;
    80005384:	557d                	li	a0,-1
    80005386:	64aa                	ld	s1,136(sp)
    80005388:	bff9                	j	80005366 <sys_chdir+0x5c>

000000008000538a <sys_exec>:

uint64
sys_exec(void)
{
    8000538a:	7121                	addi	sp,sp,-448
    8000538c:	ff06                	sd	ra,440(sp)
    8000538e:	fb22                	sd	s0,432(sp)
    80005390:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005392:	e4840593          	addi	a1,s0,-440
    80005396:	4505                	li	a0,1
    80005398:	c98fd0ef          	jal	80002830 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    8000539c:	08000613          	li	a2,128
    800053a0:	f5040593          	addi	a1,s0,-176
    800053a4:	4501                	li	a0,0
    800053a6:	ca6fd0ef          	jal	8000284c <argstr>
    800053aa:	87aa                	mv	a5,a0
    return -1;
    800053ac:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    800053ae:	0c07c463          	bltz	a5,80005476 <sys_exec+0xec>
    800053b2:	f726                	sd	s1,424(sp)
    800053b4:	f34a                	sd	s2,416(sp)
    800053b6:	ef4e                	sd	s3,408(sp)
    800053b8:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    800053ba:	10000613          	li	a2,256
    800053be:	4581                	li	a1,0
    800053c0:	e5040513          	addi	a0,s0,-432
    800053c4:	8d1fb0ef          	jal	80000c94 <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    800053c8:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800053cc:	89a6                	mv	s3,s1
    800053ce:	4901                	li	s2,0
    if (i >= NELEM(argv)) {
    800053d0:	02000a13          	li	s4,32
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800053d4:	00391513          	slli	a0,s2,0x3
    800053d8:	e4040593          	addi	a1,s0,-448
    800053dc:	e4843783          	ld	a5,-440(s0)
    800053e0:	953e                	add	a0,a0,a5
    800053e2:	ba6fd0ef          	jal	80002788 <fetchaddr>
    800053e6:	02054663          	bltz	a0,80005412 <sys_exec+0x88>
      goto bad;
    }
    if (uarg == 0) {
    800053ea:	e4043783          	ld	a5,-448(s0)
    800053ee:	c3a9                	beqz	a5,80005430 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    800053f0:	f1afb0ef          	jal	80000b0a <kalloc>
    800053f4:	85aa                	mv	a1,a0
    800053f6:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    800053fa:	cd01                	beqz	a0,80005412 <sys_exec+0x88>
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800053fc:	6605                	lui	a2,0x1
    800053fe:	e4043503          	ld	a0,-448(s0)
    80005402:	bd0fd0ef          	jal	800027d2 <fetchstr>
    80005406:	00054663          	bltz	a0,80005412 <sys_exec+0x88>
    if (i >= NELEM(argv)) {
    8000540a:	0905                	addi	s2,s2,1
    8000540c:	09a1                	addi	s3,s3,8
    8000540e:	fd4913e3          	bne	s2,s4,800053d4 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005412:	f5040913          	addi	s2,s0,-176
    80005416:	6088                	ld	a0,0(s1)
    80005418:	c931                	beqz	a0,8000546c <sys_exec+0xe2>
    kfree(argv[i]);
    8000541a:	e0efb0ef          	jal	80000a28 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000541e:	04a1                	addi	s1,s1,8
    80005420:	ff249be3          	bne	s1,s2,80005416 <sys_exec+0x8c>
  return -1;
    80005424:	557d                	li	a0,-1
    80005426:	74ba                	ld	s1,424(sp)
    80005428:	791a                	ld	s2,416(sp)
    8000542a:	69fa                	ld	s3,408(sp)
    8000542c:	6a5a                	ld	s4,400(sp)
    8000542e:	a0a1                	j	80005476 <sys_exec+0xec>
      argv[i] = 0;
    80005430:	0009079b          	sext.w	a5,s2
    80005434:	078e                	slli	a5,a5,0x3
    80005436:	fd078793          	addi	a5,a5,-48
    8000543a:	97a2                	add	a5,a5,s0
    8000543c:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80005440:	e5040593          	addi	a1,s0,-432
    80005444:	f5040513          	addi	a0,s0,-176
    80005448:	b26ff0ef          	jal	8000476e <kexec>
    8000544c:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000544e:	f5040993          	addi	s3,s0,-176
    80005452:	6088                	ld	a0,0(s1)
    80005454:	c511                	beqz	a0,80005460 <sys_exec+0xd6>
    kfree(argv[i]);
    80005456:	dd2fb0ef          	jal	80000a28 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000545a:	04a1                	addi	s1,s1,8
    8000545c:	ff349be3          	bne	s1,s3,80005452 <sys_exec+0xc8>
  return ret;
    80005460:	854a                	mv	a0,s2
    80005462:	74ba                	ld	s1,424(sp)
    80005464:	791a                	ld	s2,416(sp)
    80005466:	69fa                	ld	s3,408(sp)
    80005468:	6a5a                	ld	s4,400(sp)
    8000546a:	a031                	j	80005476 <sys_exec+0xec>
  return -1;
    8000546c:	557d                	li	a0,-1
    8000546e:	74ba                	ld	s1,424(sp)
    80005470:	791a                	ld	s2,416(sp)
    80005472:	69fa                	ld	s3,408(sp)
    80005474:	6a5a                	ld	s4,400(sp)
}
    80005476:	70fa                	ld	ra,440(sp)
    80005478:	745a                	ld	s0,432(sp)
    8000547a:	6139                	addi	sp,sp,448
    8000547c:	8082                	ret

000000008000547e <sys_pipe>:

uint64
sys_pipe(void)
{
    8000547e:	7139                	addi	sp,sp,-64
    80005480:	fc06                	sd	ra,56(sp)
    80005482:	f822                	sd	s0,48(sp)
    80005484:	f426                	sd	s1,40(sp)
    80005486:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005488:	c5afc0ef          	jal	800018e2 <myproc>
    8000548c:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000548e:	fd840593          	addi	a1,s0,-40
    80005492:	4501                	li	a0,0
    80005494:	b9cfd0ef          	jal	80002830 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005498:	fc840593          	addi	a1,s0,-56
    8000549c:	fd040513          	addi	a0,s0,-48
    800054a0:	fadfe0ef          	jal	8000444c <pipealloc>
    return -1;
    800054a4:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    800054a6:	0a054663          	bltz	a0,80005552 <sys_pipe+0xd4>
  fd0 = -1;
    800054aa:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    800054ae:	fd043503          	ld	a0,-48(s0)
    800054b2:	e82ff0ef          	jal	80004b34 <fdalloc>
    800054b6:	fca42223          	sw	a0,-60(s0)
    800054ba:	08054363          	bltz	a0,80005540 <sys_pipe+0xc2>
    800054be:	fc843503          	ld	a0,-56(s0)
    800054c2:	e72ff0ef          	jal	80004b34 <fdalloc>
    800054c6:	fca42023          	sw	a0,-64(s0)
    800054ca:	06054263          	bltz	a0,8000552e <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800054ce:	4711                	li	a4,4
    800054d0:	fc440693          	addi	a3,s0,-60
    800054d4:	fd843603          	ld	a2,-40(s0)
    800054d8:	64ac                	ld	a1,72(s1)
    800054da:	68a8                	ld	a0,80(s1)
    800054dc:	83cfc0ef          	jal	80001518 <copyout>
    800054e0:	00054f63          	bltz	a0,800054fe <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    800054e4:	4711                	li	a4,4
    800054e6:	fc040693          	addi	a3,s0,-64
    800054ea:	fd843603          	ld	a2,-40(s0)
    800054ee:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800054f0:	64ac                	ld	a1,72(s1)
    800054f2:	68a8                	ld	a0,80(s1)
    800054f4:	824fc0ef          	jal	80001518 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800054f8:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800054fa:	04055c63          	bgez	a0,80005552 <sys_pipe+0xd4>
    p->ofile[fd0] = 0;
    800054fe:	fc442783          	lw	a5,-60(s0)
    80005502:	07e9                	addi	a5,a5,26
    80005504:	078e                	slli	a5,a5,0x3
    80005506:	97a6                	add	a5,a5,s1
    80005508:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    8000550c:	fc042783          	lw	a5,-64(s0)
    80005510:	07e9                	addi	a5,a5,26
    80005512:	078e                	slli	a5,a5,0x3
    80005514:	94be                	add	s1,s1,a5
    80005516:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    8000551a:	fd043503          	ld	a0,-48(s0)
    8000551e:	c03fe0ef          	jal	80004120 <fileclose>
    fileclose(wf);
    80005522:	fc843503          	ld	a0,-56(s0)
    80005526:	bfbfe0ef          	jal	80004120 <fileclose>
    return -1;
    8000552a:	57fd                	li	a5,-1
    8000552c:	a01d                	j	80005552 <sys_pipe+0xd4>
    if (fd0 >= 0)
    8000552e:	fc442783          	lw	a5,-60(s0)
    80005532:	0007c763          	bltz	a5,80005540 <sys_pipe+0xc2>
      p->ofile[fd0] = 0;
    80005536:	07e9                	addi	a5,a5,26
    80005538:	078e                	slli	a5,a5,0x3
    8000553a:	97a6                	add	a5,a5,s1
    8000553c:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005540:	fd043503          	ld	a0,-48(s0)
    80005544:	bddfe0ef          	jal	80004120 <fileclose>
    fileclose(wf);
    80005548:	fc843503          	ld	a0,-56(s0)
    8000554c:	bd5fe0ef          	jal	80004120 <fileclose>
    return -1;
    80005550:	57fd                	li	a5,-1
}
    80005552:	853e                	mv	a0,a5
    80005554:	70e2                	ld	ra,56(sp)
    80005556:	7442                	ld	s0,48(sp)
    80005558:	74a2                	ld	s1,40(sp)
    8000555a:	6121                	addi	sp,sp,64
    8000555c:	8082                	ret
	...

0000000080005560 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005560:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005562:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005564:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005566:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005568:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000556a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000556c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    8000556e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005570:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005572:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005574:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005576:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005578:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000557a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000557c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    8000557e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005580:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005582:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005584:	91afd0ef          	jal	8000269e <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005588:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000558a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000558c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    8000558e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005590:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005592:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005594:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005596:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005598:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000559a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000559c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    8000559e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800055a0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800055a2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800055a4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800055a6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800055a8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800055aa:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800055ac:	10200073          	sret
	...

00000000800055be <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800055be:	1141                	addi	sp,sp,-16
    800055c0:	e422                	sd	s0,8(sp)
    800055c2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    800055c4:	0c0007b7          	lui	a5,0xc000
    800055c8:	4705                	li	a4,1
    800055ca:	d798                	sw	a4,40(a5)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    800055cc:	0c0007b7          	lui	a5,0xc000
    800055d0:	c3d8                	sw	a4,4(a5)
}
    800055d2:	6422                	ld	s0,8(sp)
    800055d4:	0141                	addi	sp,sp,16
    800055d6:	8082                	ret

00000000800055d8 <plicinithart>:

void
plicinithart(void)
{
    800055d8:	1141                	addi	sp,sp,-16
    800055da:	e406                	sd	ra,8(sp)
    800055dc:	e022                	sd	s0,0(sp)
    800055de:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800055e0:	ad6fc0ef          	jal	800018b6 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    800055e4:	0085179b          	slliw	a5,a0,0x8
    800055e8:	0c002737          	lui	a4,0xc002
    800055ec:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    800055f0:	97ba                	add	a5,a5,a4
    800055f2:	40200713          	li	a4,1026
    800055f6:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    800055f8:	00d5151b          	slliw	a0,a0,0xd
    800055fc:	0c2017b7          	lui	a5,0xc201
    80005600:	953e                	add	a0,a0,a5
    80005602:	00052023          	sw	zero,0(a0)
}
    80005606:	60a2                	ld	ra,8(sp)
    80005608:	6402                	ld	s0,0(sp)
    8000560a:	0141                	addi	sp,sp,16
    8000560c:	8082                	ret

000000008000560e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000560e:	1141                	addi	sp,sp,-16
    80005610:	e406                	sd	ra,8(sp)
    80005612:	e022                	sd	s0,0(sp)
    80005614:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005616:	aa0fc0ef          	jal	800018b6 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    8000561a:	00d5151b          	slliw	a0,a0,0xd
    8000561e:	0c2017b7          	lui	a5,0xc201
    80005622:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005624:	953e                	add	a0,a0,a5
    80005626:	4108                	lw	a0,0(a0)
  return irq;
}
    80005628:	60a2                	ld	ra,8(sp)
    8000562a:	6402                	ld	s0,0(sp)
    8000562c:	0141                	addi	sp,sp,16
    8000562e:	8082                	ret

0000000080005630 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005630:	1101                	addi	sp,sp,-32
    80005632:	ec06                	sd	ra,24(sp)
    80005634:	e822                	sd	s0,16(sp)
    80005636:	e426                	sd	s1,8(sp)
    80005638:	1000                	addi	s0,sp,32
    8000563a:	84aa                	mv	s1,a0
  int hart = cpuid();
    8000563c:	a7afc0ef          	jal	800018b6 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005640:	00d5179b          	slliw	a5,a0,0xd
    80005644:	0c201737          	lui	a4,0xc201
    80005648:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    8000564a:	97ba                	add	a5,a5,a4
    8000564c:	2481                	sext.w	s1,s1
    8000564e:	c384                	sw	s1,0(a5)
}
    80005650:	60e2                	ld	ra,24(sp)
    80005652:	6442                	ld	s0,16(sp)
    80005654:	64a2                	ld	s1,8(sp)
    80005656:	6105                	addi	sp,sp,32
    80005658:	8082                	ret

000000008000565a <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    8000565a:	1141                	addi	sp,sp,-16
    8000565c:	e406                	sd	ra,8(sp)
    8000565e:	e022                	sd	s0,0(sp)
    80005660:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005662:	479d                	li	a5,7
    80005664:	04a7ca63          	blt	a5,a0,800056b8 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005668:	0001e797          	auipc	a5,0x1e
    8000566c:	d7078793          	addi	a5,a5,-656 # 800233d8 <disk>
    80005670:	97aa                	add	a5,a5,a0
    80005672:	0187c783          	lbu	a5,24(a5)
    80005676:	e7b9                	bnez	a5,800056c4 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005678:	00451693          	slli	a3,a0,0x4
    8000567c:	0001e797          	auipc	a5,0x1e
    80005680:	d5c78793          	addi	a5,a5,-676 # 800233d8 <disk>
    80005684:	6398                	ld	a4,0(a5)
    80005686:	9736                	add	a4,a4,a3
    80005688:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    8000568c:	6398                	ld	a4,0(a5)
    8000568e:	9736                	add	a4,a4,a3
    80005690:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005694:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005698:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    8000569c:	97aa                	add	a5,a5,a0
    8000569e:	4705                	li	a4,1
    800056a0:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800056a4:	0001e517          	auipc	a0,0x1e
    800056a8:	d4c50513          	addi	a0,a0,-692 # 800233f0 <disk+0x18>
    800056ac:	8c1fc0ef          	jal	80001f6c <wakeup>
}
    800056b0:	60a2                	ld	ra,8(sp)
    800056b2:	6402                	ld	s0,0(sp)
    800056b4:	0141                	addi	sp,sp,16
    800056b6:	8082                	ret
    panic("free_desc 1");
    800056b8:	00002517          	auipc	a0,0x2
    800056bc:	f7850513          	addi	a0,a0,-136 # 80007630 <etext+0x630>
    800056c0:	930fb0ef          	jal	800007f0 <panic>
    panic("free_desc 2");
    800056c4:	00002517          	auipc	a0,0x2
    800056c8:	f7c50513          	addi	a0,a0,-132 # 80007640 <etext+0x640>
    800056cc:	924fb0ef          	jal	800007f0 <panic>

00000000800056d0 <virtio_disk_init>:
{
    800056d0:	1101                	addi	sp,sp,-32
    800056d2:	ec06                	sd	ra,24(sp)
    800056d4:	e822                	sd	s0,16(sp)
    800056d6:	e426                	sd	s1,8(sp)
    800056d8:	e04a                	sd	s2,0(sp)
    800056da:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800056dc:	00002597          	auipc	a1,0x2
    800056e0:	f7458593          	addi	a1,a1,-140 # 80007650 <etext+0x650>
    800056e4:	0001e517          	auipc	a0,0x1e
    800056e8:	e1c50513          	addi	a0,a0,-484 # 80023500 <disk+0x128>
    800056ec:	c6efb0ef          	jal	80000b5a <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800056f0:	100017b7          	lui	a5,0x10001
    800056f4:	4398                	lw	a4,0(a5)
    800056f6:	2701                	sext.w	a4,a4
    800056f8:	747277b7          	lui	a5,0x74727
    800056fc:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005700:	18f71063          	bne	a4,a5,80005880 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005704:	100017b7          	lui	a5,0x10001
    80005708:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    8000570a:	439c                	lw	a5,0(a5)
    8000570c:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000570e:	4709                	li	a4,2
    80005710:	16e79863          	bne	a5,a4,80005880 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005714:	100017b7          	lui	a5,0x10001
    80005718:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    8000571a:	439c                	lw	a5,0(a5)
    8000571c:	2781                	sext.w	a5,a5
    8000571e:	16e79163          	bne	a5,a4,80005880 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005722:	100017b7          	lui	a5,0x10001
    80005726:	47d8                	lw	a4,12(a5)
    80005728:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000572a:	554d47b7          	lui	a5,0x554d4
    8000572e:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005732:	14f71763          	bne	a4,a5,80005880 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005736:	100017b7          	lui	a5,0x10001
    8000573a:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000573e:	4705                	li	a4,1
    80005740:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005742:	470d                	li	a4,3
    80005744:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005746:	10001737          	lui	a4,0x10001
    8000574a:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    8000574c:	c7ffe737          	lui	a4,0xc7ffe
    80005750:	55f70713          	addi	a4,a4,1375 # ffffffffc7ffe55f <end+0xffffffff47fdb047>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005754:	8ef9                	and	a3,a3,a4
    80005756:	10001737          	lui	a4,0x10001
    8000575a:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000575c:	472d                	li	a4,11
    8000575e:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005760:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005764:	439c                	lw	a5,0(a5)
    80005766:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000576a:	8ba1                	andi	a5,a5,8
    8000576c:	12078063          	beqz	a5,8000588c <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005770:	100017b7          	lui	a5,0x10001
    80005774:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005778:	100017b7          	lui	a5,0x10001
    8000577c:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80005780:	439c                	lw	a5,0(a5)
    80005782:	2781                	sext.w	a5,a5
    80005784:	10079a63          	bnez	a5,80005898 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005788:	100017b7          	lui	a5,0x10001
    8000578c:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80005790:	439c                	lw	a5,0(a5)
    80005792:	2781                	sext.w	a5,a5
  if (max == 0)
    80005794:	10078863          	beqz	a5,800058a4 <virtio_disk_init+0x1d4>
  if (max < NUM)
    80005798:	471d                	li	a4,7
    8000579a:	10f77b63          	bgeu	a4,a5,800058b0 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    8000579e:	b6cfb0ef          	jal	80000b0a <kalloc>
    800057a2:	0001e497          	auipc	s1,0x1e
    800057a6:	c3648493          	addi	s1,s1,-970 # 800233d8 <disk>
    800057aa:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800057ac:	b5efb0ef          	jal	80000b0a <kalloc>
    800057b0:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800057b2:	b58fb0ef          	jal	80000b0a <kalloc>
    800057b6:	87aa                	mv	a5,a0
    800057b8:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    800057ba:	6088                	ld	a0,0(s1)
    800057bc:	10050063          	beqz	a0,800058bc <virtio_disk_init+0x1ec>
    800057c0:	0001e717          	auipc	a4,0x1e
    800057c4:	c2073703          	ld	a4,-992(a4) # 800233e0 <disk+0x8>
    800057c8:	0e070a63          	beqz	a4,800058bc <virtio_disk_init+0x1ec>
    800057cc:	0e078863          	beqz	a5,800058bc <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    800057d0:	6605                	lui	a2,0x1
    800057d2:	4581                	li	a1,0
    800057d4:	cc0fb0ef          	jal	80000c94 <memset>
  memset(disk.avail, 0, PGSIZE);
    800057d8:	0001e497          	auipc	s1,0x1e
    800057dc:	c0048493          	addi	s1,s1,-1024 # 800233d8 <disk>
    800057e0:	6605                	lui	a2,0x1
    800057e2:	4581                	li	a1,0
    800057e4:	6488                	ld	a0,8(s1)
    800057e6:	caefb0ef          	jal	80000c94 <memset>
  memset(disk.used, 0, PGSIZE);
    800057ea:	6605                	lui	a2,0x1
    800057ec:	4581                	li	a1,0
    800057ee:	6888                	ld	a0,16(s1)
    800057f0:	ca4fb0ef          	jal	80000c94 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800057f4:	100017b7          	lui	a5,0x10001
    800057f8:	4721                	li	a4,8
    800057fa:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800057fc:	4098                	lw	a4,0(s1)
    800057fe:	100017b7          	lui	a5,0x10001
    80005802:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005806:	40d8                	lw	a4,4(s1)
    80005808:	100017b7          	lui	a5,0x10001
    8000580c:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005810:	649c                	ld	a5,8(s1)
    80005812:	0007869b          	sext.w	a3,a5
    80005816:	10001737          	lui	a4,0x10001
    8000581a:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    8000581e:	9781                	srai	a5,a5,0x20
    80005820:	10001737          	lui	a4,0x10001
    80005824:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005828:	689c                	ld	a5,16(s1)
    8000582a:	0007869b          	sext.w	a3,a5
    8000582e:	10001737          	lui	a4,0x10001
    80005832:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005836:	9781                	srai	a5,a5,0x20
    80005838:	10001737          	lui	a4,0x10001
    8000583c:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005840:	10001737          	lui	a4,0x10001
    80005844:	4785                	li	a5,1
    80005846:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005848:	00f48c23          	sb	a5,24(s1)
    8000584c:	00f48ca3          	sb	a5,25(s1)
    80005850:	00f48d23          	sb	a5,26(s1)
    80005854:	00f48da3          	sb	a5,27(s1)
    80005858:	00f48e23          	sb	a5,28(s1)
    8000585c:	00f48ea3          	sb	a5,29(s1)
    80005860:	00f48f23          	sb	a5,30(s1)
    80005864:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005868:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    8000586c:	100017b7          	lui	a5,0x10001
    80005870:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    80005874:	60e2                	ld	ra,24(sp)
    80005876:	6442                	ld	s0,16(sp)
    80005878:	64a2                	ld	s1,8(sp)
    8000587a:	6902                	ld	s2,0(sp)
    8000587c:	6105                	addi	sp,sp,32
    8000587e:	8082                	ret
    panic("could not find virtio disk");
    80005880:	00002517          	auipc	a0,0x2
    80005884:	de050513          	addi	a0,a0,-544 # 80007660 <etext+0x660>
    80005888:	f69fa0ef          	jal	800007f0 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000588c:	00002517          	auipc	a0,0x2
    80005890:	df450513          	addi	a0,a0,-524 # 80007680 <etext+0x680>
    80005894:	f5dfa0ef          	jal	800007f0 <panic>
    panic("virtio disk should not be ready");
    80005898:	00002517          	auipc	a0,0x2
    8000589c:	e0850513          	addi	a0,a0,-504 # 800076a0 <etext+0x6a0>
    800058a0:	f51fa0ef          	jal	800007f0 <panic>
    panic("virtio disk has no queue 0");
    800058a4:	00002517          	auipc	a0,0x2
    800058a8:	e1c50513          	addi	a0,a0,-484 # 800076c0 <etext+0x6c0>
    800058ac:	f45fa0ef          	jal	800007f0 <panic>
    panic("virtio disk max queue too short");
    800058b0:	00002517          	auipc	a0,0x2
    800058b4:	e3050513          	addi	a0,a0,-464 # 800076e0 <etext+0x6e0>
    800058b8:	f39fa0ef          	jal	800007f0 <panic>
    panic("virtio disk kalloc");
    800058bc:	00002517          	auipc	a0,0x2
    800058c0:	e4450513          	addi	a0,a0,-444 # 80007700 <etext+0x700>
    800058c4:	f2dfa0ef          	jal	800007f0 <panic>

00000000800058c8 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800058c8:	7159                	addi	sp,sp,-112
    800058ca:	f486                	sd	ra,104(sp)
    800058cc:	f0a2                	sd	s0,96(sp)
    800058ce:	eca6                	sd	s1,88(sp)
    800058d0:	e8ca                	sd	s2,80(sp)
    800058d2:	e4ce                	sd	s3,72(sp)
    800058d4:	e0d2                	sd	s4,64(sp)
    800058d6:	fc56                	sd	s5,56(sp)
    800058d8:	f85a                	sd	s6,48(sp)
    800058da:	f45e                	sd	s7,40(sp)
    800058dc:	f062                	sd	s8,32(sp)
    800058de:	ec66                	sd	s9,24(sp)
    800058e0:	1880                	addi	s0,sp,112
    800058e2:	8a2a                	mv	s4,a0
    800058e4:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800058e6:	00c52c83          	lw	s9,12(a0)
    800058ea:	001c9c9b          	slliw	s9,s9,0x1
    800058ee:	1c82                	slli	s9,s9,0x20
    800058f0:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800058f4:	0001e517          	auipc	a0,0x1e
    800058f8:	c0c50513          	addi	a0,a0,-1012 # 80023500 <disk+0x128>
    800058fc:	ad4fb0ef          	jal	80000bd0 <acquire>
  for (int i = 0; i < 3; i++) {
    80005900:	4981                	li	s3,0
  for (int i = 0; i < NUM; i++) {
    80005902:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005904:	0001eb17          	auipc	s6,0x1e
    80005908:	ad4b0b13          	addi	s6,s6,-1324 # 800233d8 <disk>
  for (int i = 0; i < 3; i++) {
    8000590c:	4a8d                	li	s5,3
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000590e:	0001ec17          	auipc	s8,0x1e
    80005912:	ae2c0c13          	addi	s8,s8,-1310 # 800233f0 <disk+0x18>
    80005916:	a0bd                	j	80005984 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005918:	00fb0733          	add	a4,s6,a5
    8000591c:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005920:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005922:	0207c563          	bltz	a5,8000594c <virtio_disk_rw+0x84>
  for (int i = 0; i < 3; i++) {
    80005926:	2905                	addiw	s2,s2,1
    80005928:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    8000592a:	07590163          	beq	s2,s5,8000598c <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    8000592e:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80005930:	0001e717          	auipc	a4,0x1e
    80005934:	aa870713          	addi	a4,a4,-1368 # 800233d8 <disk>
    80005938:	87ce                	mv	a5,s3
    if (disk.free[i]) {
    8000593a:	01874683          	lbu	a3,24(a4)
    8000593e:	fee9                	bnez	a3,80005918 <virtio_disk_rw+0x50>
  for (int i = 0; i < NUM; i++) {
    80005940:	2785                	addiw	a5,a5,1
    80005942:	0705                	addi	a4,a4,1
    80005944:	fe979be3          	bne	a5,s1,8000593a <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005948:	57fd                	li	a5,-1
    8000594a:	c19c                	sw	a5,0(a1)
      for (int j = 0; j < i; j++)
    8000594c:	01205d63          	blez	s2,80005966 <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005950:	f9042503          	lw	a0,-112(s0)
    80005954:	d07ff0ef          	jal	8000565a <free_desc>
      for (int j = 0; j < i; j++)
    80005958:	4785                	li	a5,1
    8000595a:	0127d663          	bge	a5,s2,80005966 <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    8000595e:	f9442503          	lw	a0,-108(s0)
    80005962:	cf9ff0ef          	jal	8000565a <free_desc>
    sleep_prepare(&disk.free[0]);
    80005966:	8562                	mv	a0,s8
    80005968:	d98fc0ef          	jal	80001f00 <sleep_prepare>
    release(&disk.vdisk_lock);
    8000596c:	0001e917          	auipc	s2,0x1e
    80005970:	b9490913          	addi	s2,s2,-1132 # 80023500 <disk+0x128>
    80005974:	854a                	mv	a0,s2
    80005976:	ae6fb0ef          	jal	80000c5c <release>
    sleep();
    8000597a:	dc2fc0ef          	jal	80001f3c <sleep>
    acquire(&disk.vdisk_lock);
    8000597e:	854a                	mv	a0,s2
    80005980:	a50fb0ef          	jal	80000bd0 <acquire>
  for (int i = 0; i < 3; i++) {
    80005984:	f9040613          	addi	a2,s0,-112
    80005988:	894e                	mv	s2,s3
    8000598a:	b755                	j	8000592e <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000598c:	f9042503          	lw	a0,-112(s0)
    80005990:	00451693          	slli	a3,a0,0x4

  if (write)
    80005994:	0001e797          	auipc	a5,0x1e
    80005998:	a4478793          	addi	a5,a5,-1468 # 800233d8 <disk>
    8000599c:	00a50713          	addi	a4,a0,10
    800059a0:	0712                	slli	a4,a4,0x4
    800059a2:	973e                	add	a4,a4,a5
    800059a4:	01703633          	snez	a2,s7
    800059a8:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800059aa:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800059ae:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    800059b2:	6398                	ld	a4,0(a5)
    800059b4:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800059b6:	0a868613          	addi	a2,a3,168
    800059ba:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    800059bc:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800059be:	6390                	ld	a2,0(a5)
    800059c0:	00d605b3          	add	a1,a2,a3
    800059c4:	4741                	li	a4,16
    800059c6:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800059c8:	4805                	li	a6,1
    800059ca:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    800059ce:	f9442703          	lw	a4,-108(s0)
    800059d2:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64)b->data;
    800059d6:	0712                	slli	a4,a4,0x4
    800059d8:	963a                	add	a2,a2,a4
    800059da:	058a0593          	addi	a1,s4,88
    800059de:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800059e0:	0007b883          	ld	a7,0(a5)
    800059e4:	9746                	add	a4,a4,a7
    800059e6:	40000613          	li	a2,1024
    800059ea:	c710                	sw	a2,8(a4)
  if (write)
    800059ec:	001bb613          	seqz	a2,s7
    800059f0:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800059f4:	00166613          	ori	a2,a2,1
    800059f8:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800059fc:	f9842583          	lw	a1,-104(s0)
    80005a00:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005a04:	00250613          	addi	a2,a0,2
    80005a08:	0612                	slli	a2,a2,0x4
    80005a0a:	963e                	add	a2,a2,a5
    80005a0c:	577d                	li	a4,-1
    80005a0e:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005a12:	0592                	slli	a1,a1,0x4
    80005a14:	98ae                	add	a7,a7,a1
    80005a16:	03068713          	addi	a4,a3,48
    80005a1a:	973e                	add	a4,a4,a5
    80005a1c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005a20:	6398                	ld	a4,0(a5)
    80005a22:	972e                	add	a4,a4,a1
    80005a24:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005a28:	4689                	li	a3,2
    80005a2a:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005a2e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005a32:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80005a36:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005a3a:	6794                	ld	a3,8(a5)
    80005a3c:	0026d703          	lhu	a4,2(a3)
    80005a40:	8b1d                	andi	a4,a4,7
    80005a42:	0706                	slli	a4,a4,0x1
    80005a44:	96ba                	add	a3,a3,a4
    80005a46:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005a4a:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005a4e:	6798                	ld	a4,8(a5)
    80005a50:	00275783          	lhu	a5,2(a4)
    80005a54:	2785                	addiw	a5,a5,1
    80005a56:	00f71123          	sh	a5,2(a4)
    80005a5a:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005a5e:	100017b7          	lui	a5,0x10001
    80005a62:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005a66:	004a2783          	lw	a5,4(s4)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005a6a:	0001e497          	auipc	s1,0x1e
    80005a6e:	a9648493          	addi	s1,s1,-1386 # 80023500 <disk+0x128>
  while (b->disk == 1) {
    80005a72:	4905                	li	s2,1
    80005a74:	03079163          	bne	a5,a6,80005a96 <virtio_disk_rw+0x1ce>
    sleep_prepare(b);
    80005a78:	8552                	mv	a0,s4
    80005a7a:	c86fc0ef          	jal	80001f00 <sleep_prepare>
    release(&disk.vdisk_lock);
    80005a7e:	8526                	mv	a0,s1
    80005a80:	9dcfb0ef          	jal	80000c5c <release>
    sleep();
    80005a84:	cb8fc0ef          	jal	80001f3c <sleep>
    acquire(&disk.vdisk_lock);
    80005a88:	8526                	mv	a0,s1
    80005a8a:	946fb0ef          	jal	80000bd0 <acquire>
  while (b->disk == 1) {
    80005a8e:	004a2783          	lw	a5,4(s4)
    80005a92:	ff2783e3          	beq	a5,s2,80005a78 <virtio_disk_rw+0x1b0>
  }

  disk.info[idx[0]].b = 0;
    80005a96:	f9042903          	lw	s2,-112(s0)
    80005a9a:	00290713          	addi	a4,s2,2
    80005a9e:	0712                	slli	a4,a4,0x4
    80005aa0:	0001e797          	auipc	a5,0x1e
    80005aa4:	93878793          	addi	a5,a5,-1736 # 800233d8 <disk>
    80005aa8:	97ba                	add	a5,a5,a4
    80005aaa:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005aae:	0001e997          	auipc	s3,0x1e
    80005ab2:	92a98993          	addi	s3,s3,-1750 # 800233d8 <disk>
    80005ab6:	00491713          	slli	a4,s2,0x4
    80005aba:	0009b783          	ld	a5,0(s3)
    80005abe:	97ba                	add	a5,a5,a4
    80005ac0:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005ac4:	854a                	mv	a0,s2
    80005ac6:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005aca:	b91ff0ef          	jal	8000565a <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80005ace:	8885                	andi	s1,s1,1
    80005ad0:	f0fd                	bnez	s1,80005ab6 <virtio_disk_rw+0x1ee>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005ad2:	0001e517          	auipc	a0,0x1e
    80005ad6:	a2e50513          	addi	a0,a0,-1490 # 80023500 <disk+0x128>
    80005ada:	982fb0ef          	jal	80000c5c <release>
}
    80005ade:	70a6                	ld	ra,104(sp)
    80005ae0:	7406                	ld	s0,96(sp)
    80005ae2:	64e6                	ld	s1,88(sp)
    80005ae4:	6946                	ld	s2,80(sp)
    80005ae6:	69a6                	ld	s3,72(sp)
    80005ae8:	6a06                	ld	s4,64(sp)
    80005aea:	7ae2                	ld	s5,56(sp)
    80005aec:	7b42                	ld	s6,48(sp)
    80005aee:	7ba2                	ld	s7,40(sp)
    80005af0:	7c02                	ld	s8,32(sp)
    80005af2:	6ce2                	ld	s9,24(sp)
    80005af4:	6165                	addi	sp,sp,112
    80005af6:	8082                	ret

0000000080005af8 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005af8:	1101                	addi	sp,sp,-32
    80005afa:	ec06                	sd	ra,24(sp)
    80005afc:	e822                	sd	s0,16(sp)
    80005afe:	e426                	sd	s1,8(sp)
    80005b00:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005b02:	0001e497          	auipc	s1,0x1e
    80005b06:	8d648493          	addi	s1,s1,-1834 # 800233d8 <disk>
    80005b0a:	0001e517          	auipc	a0,0x1e
    80005b0e:	9f650513          	addi	a0,a0,-1546 # 80023500 <disk+0x128>
    80005b12:	8befb0ef          	jal	80000bd0 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005b16:	100017b7          	lui	a5,0x10001
    80005b1a:	53b8                	lw	a4,96(a5)
    80005b1c:	8b0d                	andi	a4,a4,3
    80005b1e:	100017b7          	lui	a5,0x10001
    80005b22:	d3f8                	sw	a4,100(a5)
    80005b24:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005b28:	689c                	ld	a5,16(s1)
    80005b2a:	0204d703          	lhu	a4,32(s1)
    80005b2e:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005b32:	04f70663          	beq	a4,a5,80005b7e <virtio_disk_intr+0x86>
    80005b36:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005b3a:	6898                	ld	a4,16(s1)
    80005b3c:	0204d783          	lhu	a5,32(s1)
    80005b40:	8b9d                	andi	a5,a5,7
    80005b42:	078e                	slli	a5,a5,0x3
    80005b44:	97ba                	add	a5,a5,a4
    80005b46:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005b48:	00278713          	addi	a4,a5,2
    80005b4c:	0712                	slli	a4,a4,0x4
    80005b4e:	9726                	add	a4,a4,s1
    80005b50:	01074703          	lbu	a4,16(a4)
    80005b54:	e321                	bnez	a4,80005b94 <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005b56:	0789                	addi	a5,a5,2
    80005b58:	0792                	slli	a5,a5,0x4
    80005b5a:	97a6                	add	a5,a5,s1
    80005b5c:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80005b5e:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005b62:	c0afc0ef          	jal	80001f6c <wakeup>

    disk.used_idx += 1;
    80005b66:	0204d783          	lhu	a5,32(s1)
    80005b6a:	2785                	addiw	a5,a5,1
    80005b6c:	17c2                	slli	a5,a5,0x30
    80005b6e:	93c1                	srli	a5,a5,0x30
    80005b70:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80005b74:	6898                	ld	a4,16(s1)
    80005b76:	00275703          	lhu	a4,2(a4)
    80005b7a:	faf71ee3          	bne	a4,a5,80005b36 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005b7e:	0001e517          	auipc	a0,0x1e
    80005b82:	98250513          	addi	a0,a0,-1662 # 80023500 <disk+0x128>
    80005b86:	8d6fb0ef          	jal	80000c5c <release>
}
    80005b8a:	60e2                	ld	ra,24(sp)
    80005b8c:	6442                	ld	s0,16(sp)
    80005b8e:	64a2                	ld	s1,8(sp)
    80005b90:	6105                	addi	sp,sp,32
    80005b92:	8082                	ret
      panic("virtio_disk_intr status");
    80005b94:	00002517          	auipc	a0,0x2
    80005b98:	b8450513          	addi	a0,a0,-1148 # 80007718 <etext+0x718>
    80005b9c:	c55fa0ef          	jal	800007f0 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	0000100f          	fence.i
    800060a0:	12000073          	sfence.vma
    800060a4:	18051073          	csrw	satp,a0
    800060a8:	12000073          	sfence.vma
    800060ac:	02000537          	lui	a0,0x2000
    800060b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060b2:	0536                	slli	a0,a0,0xd
    800060b4:	02853083          	ld	ra,40(a0)
    800060b8:	03053103          	ld	sp,48(a0)
    800060bc:	03853183          	ld	gp,56(a0)
    800060c0:	04053203          	ld	tp,64(a0)
    800060c4:	04853283          	ld	t0,72(a0)
    800060c8:	05053303          	ld	t1,80(a0)
    800060cc:	05853383          	ld	t2,88(a0)
    800060d0:	7120                	ld	s0,96(a0)
    800060d2:	7524                	ld	s1,104(a0)
    800060d4:	7d2c                	ld	a1,120(a0)
    800060d6:	6150                	ld	a2,128(a0)
    800060d8:	6554                	ld	a3,136(a0)
    800060da:	6958                	ld	a4,144(a0)
    800060dc:	6d5c                	ld	a5,152(a0)
    800060de:	0a053803          	ld	a6,160(a0)
    800060e2:	0a853883          	ld	a7,168(a0)
    800060e6:	0b053903          	ld	s2,176(a0)
    800060ea:	0b853983          	ld	s3,184(a0)
    800060ee:	0c053a03          	ld	s4,192(a0)
    800060f2:	0c853a83          	ld	s5,200(a0)
    800060f6:	0d053b03          	ld	s6,208(a0)
    800060fa:	0d853b83          	ld	s7,216(a0)
    800060fe:	0e053c03          	ld	s8,224(a0)
    80006102:	0e853c83          	ld	s9,232(a0)
    80006106:	0f053d03          	ld	s10,240(a0)
    8000610a:	0f853d83          	ld	s11,248(a0)
    8000610e:	10053e03          	ld	t3,256(a0)
    80006112:	10853e83          	ld	t4,264(a0)
    80006116:	11053f03          	ld	t5,272(a0)
    8000611a:	11853f83          	ld	t6,280(a0)
    8000611e:	7928                	ld	a0,112(a0)
    80006120:	10200073          	sret
	...

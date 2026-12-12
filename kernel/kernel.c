#include <stdint.h>
#include <stddef.h>
#define MAGIC 0x36d76289u
struct tag{uint32_t type,size;}__attribute__((packed));
struct fbt{uint32_t type,size;uint64_t addr;uint32_t pitch,w,h;uint8_t bpp,kind;uint16_t reserved;uint8_t rp,rs,gp,gs,bp,bs;}__attribute__((packed));
static volatile uint32_t *fb; static unsigned stride,W,H,x,y; static uint32_t fg,bg;
static inline void outb(uint16_t p,uint8_t v){__asm__ volatile("outb %0,%1"::"a"(v),"Nd"(p));}
static inline uint8_t inb(uint16_t p){uint8_t v;__asm__ volatile("inb %1,%0":"=a"(v):"Nd"(p));return v;}
static uint32_t rgb(unsigned r,unsigned g,unsigned b){return(r<<16)|(g<<8)|b;}
static void rect(unsigned a,unsigned b,unsigned w,unsigned h,uint32_t c){for(unsigned j=b;j<b+h&&j<H;j++)for(unsigned i=a;i<a+w&&i<W;i++)fb[j*stride+i]=c;}
static uint8_t glyph(char c,unsigned r){
 static const uint8_t A[26][7]={{14,17,17,31,17,17,17},{30,17,17,30,17,17,30},{14,17,16,16,16,17,14},{30,17,17,17,17,17,30},{31,16,16,30,16,16,31},{31,16,16,30,16,16,16},{14,17,16,23,17,17,15},{17,17,17,31,17,17,17},{14,4,4,4,4,4,14},{7,2,2,2,18,18,12},{17,18,20,24,20,18,17},{16,16,16,16,16,16,31},{17,27,21,21,17,17,17},{17,25,21,19,17,17,17},{14,17,17,17,17,17,14},{30,17,17,30,16,16,16},{14,17,17,17,21,18,13},{30,17,17,30,20,18,17},{15,16,16,14,1,1,30},{31,4,4,4,4,4,4},{17,17,17,17,17,17,14},{17,17,17,17,17,10,4},{17,17,17,21,21,21,10},{17,17,10,4,10,17,17},{17,17,10,4,4,4,4},{31,1,2,4,8,16,31}};
 static const uint8_t N[10][7]={{14,17,19,21,25,17,14},{4,12,4,4,4,4,14},{14,17,1,2,4,8,31},{30,1,1,14,1,1,30},{2,6,10,18,31,2,2},{31,16,16,30,1,1,30},{14,16,16,30,17,17,14},{31,1,2,4,8,8,8},{14,17,17,14,17,17,14},{14,17,17,15,1,1,14}};
 if (c >= 'a' && c <= 'z') {
  c -= 32;
 }
 if (c >= 'A' && c <= 'Z') {
  return A[c - 'A'][r];
 }
 if (c >= '0' && c <= '9') {
  return N[c - '0'][r];
 }
 switch(c){case ' ':return 0;case '.':return r==6?4:0;case ':':return(r==2||r==5)?4:0;case '-':return r==3?14:0;case '_':return r==6?31:0;case '/':return 1u<<(4-r/2);case '!':return r<5||r==6?4:0;case '?':{static const uint8_t q[7]={14,17,1,2,4,0,4};return q[r];}case '[':return(r==0||r==6)?14:8;case ']':return(r==0||r==6)?14:2;case '=':return(r==2||r==4)?14:0;case 39:return r<2?4:0;default:return 0;}}
static void draw(char c){for(unsigned j=0;j<7;j++){uint8_t bits=glyph(c,j);for(unsigned i=0;i<5;i++)fb[(y+j)*stride+x+i]=(bits&(1u<<(4-i)))?fg:bg;}for(unsigned i=0;i<6;i++)fb[(y+7)*stride+x+i]=bg;x+=6;}
static void scroll(void){for(unsigned j=0;j+10<H;j++)for(unsigned i=0;i<W;i++)fb[j*stride+i]=fb[(j+10)*stride+i];rect(0,H-10,W,10,bg);if(y>=10)y-=10;}
static void nl(void){x=0;y+=10;if(y+10>H)scroll();}
static void put(char c){if(c=='\n'){nl();return;}if(c=='\b'){if(x>=6)x-=6;rect(x,y,6,8,bg);return;}if(x+6>W)nl();draw(c);}
static void say(const char*s){while(*s)put(*s++);}
static void ok(const char*s){fg=rgb(70,220,140);say("[ OK ] ");fg=rgb(210,220,232);say(s);nl();}
static int initfb(uint32_t m,uint32_t a){if(m!=MAGIC||!a)return 0;const uint8_t*p=(void*)(uintptr_t)a;uint32_t total=*(uint32_t*)p;if(total<16)return 0;for(uint32_t o=8;o+8<=total;){const struct tag*t=(void*)(p+o);if(t->size<8||t->size>total-o)return 0;if(t->type==8&&t->size>=38){const struct fbt*f=(void*)t;if(f->kind!=1||f->bpp!=32||f->addr>0xffffffffu||f->w<640||f->h<400||f->pitch<f->w*4)return 0;fb=(void*)(uintptr_t)(uint32_t)f->addr;stride=f->pitch/4;W=f->w;H=f->h;return 1;}if(!t->type)break;o=(o+t->size+7)&~7u;}return 0;}
static int key(void){static const char map[128]={[2]='1',[3]='2',[4]='3',[5]='4',[6]='5',[7]='6',[8]='7',[9]='8',[10]='9',[11]='0',[12]='-',[14]='\b',[16]='q',[17]='w',[18]='e',[19]='r',[20]='t',[21]='y',[22]='u',[23]='i',[24]='o',[25]='p',[26]='[',[27]=']',[28]='\n',[30]='a',[31]='s',[32]='d',[33]='f',[34]='g',[35]='h',[36]='j',[37]='k',[38]='l',[39]=';',[40]=39,[43]=92,[44]='z',[45]='x',[46]='c',[47]='v',[48]='b',[49]='n',[50]='m',[51]=',',[52]='.',[53]='/',[57]=' '};if(!(inb(0x64)&1))return -1;uint8_t s=inb(0x60);if(s&128||s>=128)return -1;return map[s]?map[s]:-1;}
static void cmd(const char*s){if(!*s)return;if(!__builtin_strcmp(s,"help")){say("Commands: help clear about version echo halt reboot");nl();}else if(!__builtin_strcmp(s,"clear")){rect(0,0,W,H,bg);x=y=0;}else if(!__builtin_strcmp(s,"about")){say("Freestanding x86 kernel. No Linux userspace.");nl();}else if(!__builtin_strcmp(s,"version")){say("Development kernel 0.0.1");nl();}else if(!__builtin_strcmp(s,"halt")){say("CPU halted.");for(;;)__asm__ volatile("cli; hlt");}else if(!__builtin_strcmp(s,"reboot")){outb(0x64,0xfe);for(;;)__asm__ volatile("cli; hlt");}else if(s[0]=='e'&&s[1]=='c'&&s[2]=='h'&&s[3]=='o'&&s[4]==' '){say(s+5);nl();}else{fg=rgb(255,100,100);say("Unknown command. Type help.");nl();fg=rgb(210,220,232);}}
void kernel_main(uint32_t magic,uint32_t info){if(!initfb(magic,info)){volatile uint16_t*v=(void*)0xb8000;const char*m="KERNEL ERROR: FRAMEBUFFER UNAVAILABLE";for(unsigned i=0;m[i]&&i<80;i++)v[i]=(uint16_t)m[i]|0x4f00;for(;;)__asm__ volatile("cli; hlt");}bg=rgb(10,13,19);fg=rgb(210,220,232);rect(0,0,W,H,bg);fg=rgb(100,180,255);say("OUR OS - KERNEL STARTUP");nl();ok("Multiboot2 handoff received");ok("Kernel entry reached; bootstrap stack active");ok("RGB framebuffer validated");ok("Text console initialised");unsigned wait=100000;while((inb(0x64)&2)&&--wait){}if(wait){outb(0x64,0xae);ok("PS/2 keyboard port enabled");}else{fg=rgb(255,90,90);say("[ FAIL ] Keyboard controller unavailable");nl();}ok("Kernel command interpreter ready");nl();fg=rgb(100,180,255);say("Kernel monitor only - not a login shell.");nl();say("Type help for available commands.");nl();nl();char line[128];unsigned n=0;fg=rgb(70,220,140);say("kernel");fg=rgb(210,220,232);say("> ");for(;;){int c=key();if(c<0){__asm__ volatile("pause");continue;}if(c=='\n'){nl();line[n]=0;cmd(line);n=0;fg=rgb(70,220,140);say("kernel");fg=rgb(210,220,232);say("> ");}else if(c=='\b'){if(n){n--;put('\b');}}else if(c>=32&&c<=126&&n<127){line[n++]=c;put(c);}}}

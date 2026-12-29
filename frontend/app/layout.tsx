import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata={title:'PlantRover AI | Plant Health Monitoring',description:'Intelligent IoT plant health monitoring rover'};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="en"><body>{children}</body></html>}

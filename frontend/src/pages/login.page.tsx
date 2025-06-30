import React from 'react';
import Button from '../components/button.component';
import { useNavigate } from 'react-router-dom';

const LoginPage: React.FC = () => {
  const navigate = useNavigate();

  return (
    <div>
      <h1> Welcome to ArtiGate.</h1>
      <Button onClick={() => navigate('/')}> Go back</Button>
    </div>
  );
};

export default LoginPage;
